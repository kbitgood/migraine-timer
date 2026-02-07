#!/bin/bash

# Ralph Execution Script
# ======================
# Runs the Ralph loop for automated task execution.
#
# Usage:
#   ./ralph.sh              # Run one iteration
#   ./ralph.sh --loop       # Run continuously until all tasks done
#   ./ralph.sh --status     # Show current progress
#   ./ralph.sh --next       # Show next ready task
#   ./ralph.sh --auto       # Autonomous mode (non-interactive)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TASKS_FILE="$PROJECT_ROOT/tasks/ralph-tasks.md"
PROGRESS_FILE="$PROJECT_ROOT/scripts/ralph/progress.txt"
COMPLETED_FILE="$PROJECT_ROOT/scripts/ralph/completed-tasks.txt"
TIMEOUT_SECONDS=240
LAST_OUTPUT=""
LAST_OUTPUT_FILE=""
LAST_EXPORT_FILE=""
ARCHIVE_DIR="$PROJECT_ROOT/scripts/ralph/archive"
LAST_SESSION_ID=""

# Model configuration - uses GPT-5.2 Codex via GitHub Copilot
OPENCODE_MODEL="github-copilot/gpt-5.2-codex"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Initialize completed tasks file if it doesn't exist
if [[ ! -f "$COMPLETED_FILE" ]]; then
    touch "$COMPLETED_FILE"
fi

# Ensure archive directory exists
mkdir -p "$ARCHIVE_DIR"

# Get all task IDs from the tasks file
get_all_tasks() {
    grep -E "^### P[0-9]+-[0-9]+:" "$TASKS_FILE" | sed 's/### \(P[0-9]*-[0-9]*\):.*/\1/'
}

# Get dependencies for a task
get_dependencies() {
    local task_id="$1"
    awk "/^### $task_id:/{found=1} found && /\*\*Depends on:\*\*/{print; exit}" "$TASKS_FILE" | \
        sed 's/.*\*\*Depends on:\*\* //' | \
        sed 's/Nothing//' | \
        sed 's/,/ /g' | \
        tr -d '\r'
}

# Check if a task is completed
is_completed() {
    local task_id="$1"
    grep -q "^$task_id$" "$COMPLETED_FILE" 2>/dev/null
}

# Check if all dependencies are satisfied
dependencies_satisfied() {
    local task_id="$1"
    local deps=$(get_dependencies "$task_id")
    
    if [[ -z "$deps" || "$deps" == " " ]]; then
        return 0
    fi
    
    for dep in $deps; do
        dep=$(echo "$dep" | tr -d ' ')
        if [[ -n "$dep" ]] && ! is_completed "$dep"; then
            return 1
        fi
    done
    return 0
}

# Get the next ready task
get_next_task() {
    for task_id in $(get_all_tasks); do
        if ! is_completed "$task_id" && dependencies_satisfied "$task_id"; then
            echo "$task_id"
            return 0
        fi
    done
    return 1
}

# Get task details
get_task_details() {
    local task_id="$1"
    awk "/^### $task_id:/{found=1} found{print} found && /^\*\*Depends on:\*\*/{exit}" "$TASKS_FILE"
}

# Get task title
get_task_title() {
    local task_id="$1"
    grep "^### $task_id:" "$TASKS_FILE" | sed "s/^### $task_id: //"
}

# Mark task as completed
mark_completed() {
    local task_id="$1"
    echo "$task_id" >> "$COMPLETED_FILE"
    
    local timestamp=$(date "+%Y-%m-%d %H:%M")
    local title=$(get_task_title "$task_id")
    echo "" >> "$PROGRESS_FILE"
    echo "## $timestamp - $task_id: $title" >> "$PROGRESS_FILE"
    echo "- Completed by Ralph" >> "$PROGRESS_FILE"
    echo "---" >> "$PROGRESS_FILE"
}

# Check if task output indicates completion
task_reported_complete() {
    local output_file="$1"
    if [[ -z "$output_file" || ! -f "$output_file" ]]; then
        return 1
    fi
    grep -qE '^\s*TASK COMPLETE\s*$' "$output_file"
}

# Check if task output indicates failure/incomplete
task_reported_incomplete() {
    local output_file="$1"
    if [[ -z "$output_file" || ! -f "$output_file" ]]; then
        return 1
    fi
    grep -qE '^\s*TASK (INCOMPLETE|FAILED|BLOCKED)\s*$' "$output_file"
}

# Cleanup output file after use
cleanup_output_file() {
    if [[ -n "$LAST_OUTPUT_FILE" && -f "$LAST_OUTPUT_FILE" ]]; then
        rm -f "$LAST_OUTPUT_FILE"
    fi
    LAST_OUTPUT_FILE=""
}

# Export latest session data for handoff
export_latest_session() {
    local task_id="$1"
    local exclude_session_id="${2:-}"
    local timestamp
    timestamp=$(date "+%Y%m%d-%H%M%S")

    local session_id
    session_id=$(opencode session list --format json 2>/dev/null | python - <<'PY'
import json
import sys

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(1)

sessions = []
if isinstance(data, dict) and "sessions" in data:
    sessions = data.get("sessions") or []
elif isinstance(data, list):
    sessions = data

task_id = "${task_id}"
exclude_id = "${exclude_session_id}"
prefix = f"Ralph: {task_id}"

def session_title(s):
    if not isinstance(s, dict):
        return ""
    return s.get("title") or s.get("name") or ""

def session_id_value(s):
    if not isinstance(s, dict):
        return ""
    return s.get("id") or ""

for s in sessions:
    title = session_title(s)
    sid = session_id_value(s)
    if not sid:
        continue
    if exclude_id and sid == exclude_id:
        continue
    if title.startswith(prefix):
        print(sid)
        break
PY
)

    if [[ -z "$session_id" ]]; then
        return 1
    fi

    local export_file="$ARCHIVE_DIR/${task_id}-${timestamp}.json"
    if opencode export "$session_id" > "$export_file" 2>/dev/null; then
        LAST_EXPORT_FILE="$export_file"
        LAST_SESSION_ID="$session_id"
        return 0
    fi

    return 1
}

# Run opencode with timeout monitoring
run_opencode_with_timeout() {
    local prompt="$1"
    local task_id="$2"
    local file_to_attach="${3:-}"
    local output_file
    output_file=$(mktemp)
    LAST_OUTPUT_FILE="$output_file"
    local last_size=0
    local seconds_without_output=0
    local timeout_seconds=$TIMEOUT_SECONDS
    local display_threshold=5
    local counter_visible=false
    local subshell_pid=""
    
    cleanup() {
        if [[ -n "$subshell_pid" ]]; then
            pkill -TERM -P "$subshell_pid" 2>/dev/null
            kill "$subshell_pid" 2>/dev/null
            wait "$subshell_pid" 2>/dev/null
        fi
        rm -f "$output_file"
        exit 130
    }
    trap cleanup INT TERM
    
    (
        if [[ -n "$file_to_attach" ]]; then
            opencode run -m "$OPENCODE_MODEL" --title "Ralph: $task_id" --file "$file_to_attach" "$prompt" 2>&1 | tee "$output_file"
        else
            opencode run -m "$OPENCODE_MODEL" --title "Ralph: $task_id" "$prompt" 2>&1 | tee "$output_file"
        fi
    ) &
    subshell_pid=$!
    
    while kill -0 "$subshell_pid" 2>/dev/null; do
        sleep 1
        local current_size
        current_size=$(stat -f%z "$output_file" 2>/dev/null || stat -c%s "$output_file" 2>/dev/null || echo "0")
        
        if [[ "$current_size" -gt "$last_size" ]]; then
            last_size=$current_size
            seconds_without_output=0
            counter_visible=false
        else
            seconds_without_output=$((seconds_without_output + 1))
            
            if [[ $seconds_without_output -ge $display_threshold ]]; then
                printf "\r${YELLOW}[IDLE: %02ds]${NC}" "$seconds_without_output" >&2
                counter_visible=true
            fi
            
            if [[ $seconds_without_output -ge $timeout_seconds ]]; then
                if [[ "$counter_visible" == true ]]; then
                    printf "\r           \r" >&2
                fi
                echo -e "${RED}TIMEOUT: No output for ${timeout_seconds} seconds. Killing process...${NC}"
                
                pkill -TERM -P "$subshell_pid" 2>/dev/null
                kill "$subshell_pid" 2>/dev/null
                sleep 1
                pkill -9 -P "$subshell_pid" 2>/dev/null
                kill -9 "$subshell_pid" 2>/dev/null
                wait "$subshell_pid" 2>/dev/null
                
                LAST_OUTPUT=$(tail -20 "$output_file")
                cleanup_output_file
                trap - INT TERM
                return 2
            fi
        fi
    done
    
    if [[ "$counter_visible" == true ]]; then
        printf "\r           \r" >&2
    fi
    
    wait "$subshell_pid"
    local exit_code=$?
    LAST_OUTPUT=$(tail -200 "$output_file")
    trap - INT TERM
    return $exit_code
}

# Show status
show_status() {
    local total=$(get_all_tasks | wc -l | tr -d ' ')
    local completed=$(wc -l < "$COMPLETED_FILE" 2>/dev/null | tr -d ' ')
    local remaining=$((total - completed))
    local percent=$((completed * 100 / total))
    
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    RALPH STATUS                            ${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo -e "  Total Tasks:     ${total}"
    echo -e "  Completed:       ${GREEN}${completed}${NC}"
    echo -e "  Remaining:       ${YELLOW}${remaining}${NC}"
    echo -e "  Progress:        ${percent}%"
    echo -e "  Model:           ${OPENCODE_MODEL}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    
    local bar_width=50
    local filled=$((percent * bar_width / 100))
    local empty=$((bar_width - filled))
    echo -n "  ["
    printf "${GREEN}%${filled}s${NC}" | tr ' ' '█'
    printf "%${empty}s" | tr ' ' '░'
    echo "]"
    echo ""
    
    echo -e "${CYAN}Next ready tasks:${NC}"
    local count=0
    for task_id in $(get_all_tasks); do
        if ! is_completed "$task_id" && dependencies_satisfied "$task_id"; then
            local title=$(get_task_title "$task_id")
            echo -e "  ${GREEN}→${NC} $task_id: $title"
            count=$((count + 1))
            if [[ $count -ge 5 ]]; then
                echo "  ..."
                break
            fi
        fi
    done
    
    if [[ $count -eq 0 ]]; then
        if [[ $remaining -eq 0 ]]; then
            echo -e "  ${GREEN}✓ All tasks completed!${NC}"
        else
            echo -e "  ${RED}No tasks ready (check dependencies)${NC}"
        fi
    fi
}

# Show next task details
show_next() {
    local next_task=$(get_next_task)
    if [[ -z "$next_task" ]]; then
        echo -e "${GREEN}✓ All tasks completed or no tasks ready!${NC}"
        return 0
    fi
    
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}                    NEXT TASK                               ${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo ""
    get_task_details "$next_task"
    echo ""
}

# Execute one task with opencode
execute_task() {
    local task_id="$1"
    local title=$(get_task_title "$task_id")
    local details=$(get_task_details "$task_id")
    
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${YELLOW}Executing: $task_id - $title${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    
    local prompt="Execute Ralph task $task_id: $title

## Task Details
$details

## Instructions
1. Read scripts/ralph/progress.txt for context from previous iterations
2. Implement the task following the description above
3. Ensure all acceptance criteria are met
4. Run typecheck/build as appropriate to verify
5. After completing the work, commit your changes with message: 'feat($task_id): $title'

When complete, respond with 'TASK COMPLETE' so the script knows to continue.

IMPORTANT: Focus only on this specific task. Do not work on other tasks."

    echo "$prompt" | opencode -m "$OPENCODE_MODEL"
    
    echo ""
    echo -e "${YELLOW}Was this task completed successfully? (y/n)${NC}"
    read -r response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        mark_completed "$task_id"
        echo -e "${GREEN}✓ Task $task_id marked as completed${NC}"
        return 0
    else
        echo -e "${RED}✗ Task not marked as completed. Fix issues and try again.${NC}"
        return 1
    fi
}

# Run one iteration
run_once() {
    local next_task=$(get_next_task)
    if [[ -z "$next_task" ]]; then
        echo -e "${GREEN}✓ All tasks completed!${NC}"
        return 1
    fi
    
    execute_task "$next_task"
}

# Run loop until done or interrupted
run_loop() {
    echo -e "${CYAN}Starting Ralph loop. Press Ctrl+C to stop.${NC}"
    echo ""
    
    while true; do
        local next_task=$(get_next_task)
        if [[ -z "$next_task" ]]; then
            echo -e "${GREEN}════════════════════════════════════════════════════════${NC}"
            echo -e "${GREEN}   ✓ ALL TASKS COMPLETED!                               ${NC}"
            echo -e "${GREEN}════════════════════════════════════════════════════════${NC}"
            break
        fi
        
        if ! execute_task "$next_task"; then
            echo -e "${YELLOW}Pausing loop due to task failure. Fix and re-run.${NC}"
            break
        fi
        
        echo ""
        echo -e "${CYAN}Continuing to next task in 3 seconds...${NC}"
        sleep 3
    done
}

# Auto mode - runs with opencode in non-interactive mode
run_auto() {
    echo -e "${CYAN}Starting Ralph in AUTO mode...${NC}"
    echo ""
    
    local next_task=$(get_next_task)
    if [[ -z "$next_task" ]]; then
        echo -e "${GREEN}✓ All tasks completed!${NC}"
        return 1
    fi
    
    local title=$(get_task_title "$next_task")
    local details=$(get_task_details "$next_task")
    
    echo -e "${YELLOW}Executing: $next_task - $title${NC}"
    
    local consecutive_timeouts=0
    local attempt=1
    LAST_OUTPUT=""
    LAST_EXPORT_FILE=""
    LAST_SESSION_ID=""
    
    while true; do
        local timeout_context=""
        if [[ $consecutive_timeouts -gt 0 ]]; then
            timeout_context="

## TIMEOUT WARNING
The previous agent session timed out after $TIMEOUT_SECONDS seconds of no output. This has happened $consecutive_timeouts time(s) in a row.

Break up your tool calls into multiple steps to avoid the timeout.

Last 20 lines of output:
\`\`\`
$LAST_OUTPUT
\`\`\`

"
        fi
        
        local previous_context=""
        if [[ -n "$LAST_EXPORT_FILE" ]]; then
            previous_context="

## Previous Attempt Failed
The previous attempt did not complete this task. An OpenCode session export from that failed attempt is attached. Review it to understand what went wrong and continue from there.
"
        fi

        local prompt="You are Ralph, an autonomous task executor.
$previous_context
$timeout_context
## Current Task: $next_task
$details

## Your Mission
1. First, read scripts/ralph/progress.txt to understand what has been done before
2. Implement this specific task completely
3. Verify your work compiles/typechecks
4. Commit with message: \"feat($next_task): $title\"
5. Update scripts/ralph/progress.txt with what you did
6. When you have COMPLETELY finished and all acceptance criteria are met, end your response with exactly: TASK COMPLETE
7. If you cannot fully complete the task, end your response with exactly: TASK INCOMPLETE

## Docker Desktop (macOS)
- If Docker Desktop is required and not running, start it with: `open -a Docker`

## Quality Checklist
- [ ] Code compiles without errors
- [ ] Typecheck/build passes
- [ ] Changes are committed
- [ ] Progress file is updated

## Important Notes
- Focus ONLY on this task
- Read existing code to understand patterns
- Follow the project's code style (see AGENTS.md)
- If blocked, document why in progress.txt

Begin implementation now."

        run_opencode_with_timeout "$prompt" "$next_task" "$LAST_EXPORT_FILE"
        local exit_code=$?

        export_latest_session "$next_task" "$LAST_SESSION_ID" || true
        
        if [[ $exit_code -eq 0 ]]; then
            if task_reported_incomplete "$LAST_OUTPUT_FILE"; then
                echo -e "${RED}✗ Task reported incomplete. Retrying with new agent...${NC}"
                cleanup_output_file
                attempt=$((attempt + 1))
                sleep 2
                continue
            fi

            if task_reported_complete "$LAST_OUTPUT_FILE"; then
                mark_completed "$next_task"
                cleanup_output_file
                echo -e "${GREEN}✓ Task $next_task completed${NC}"
                echo ""
                show_status
                return 0
            fi

            echo -e "${RED}✗ Task did not report completion. Retrying with new agent...${NC}"
            cleanup_output_file
            attempt=$((attempt + 1))
            sleep 2
            continue
        elif [[ $exit_code -eq 2 ]]; then
            consecutive_timeouts=$((consecutive_timeouts + 1))
            echo -e "${YELLOW}Timeout #${consecutive_timeouts}. Retrying with context...${NC}"
            sleep 2
            continue
        else
            echo -e "${RED}✗ Task execution failed (exit code: $exit_code)${NC}"
            cleanup_output_file
            attempt=$((attempt + 1))
            sleep 2
            continue
        fi
    done
}

# Main entry point
main() {
    cd "$PROJECT_ROOT"
    
    case "${1:-}" in
        --status|-s)
            show_status
            ;;
        --next|-n)
            show_next
            ;;
        --loop|-l)
            run_loop
            ;;
        --auto|-a)
            while run_auto; do sleep 5; done;
            ;;
        --help|-h)
            echo "Ralph - Autonomous Task Executor"
            echo ""
            echo "Usage: ./ralph.sh [option]"
            echo ""
            echo "Options:"
            echo "  (none)      Run one task interactively"
            echo "  --status    Show current progress"
            echo "  --next      Show next ready task"
            echo "  --loop      Run tasks in a loop (interactive)"
            echo "  --auto      Run tasks in a loop (non-interactive)"
            echo "  --help      Show this help"
            ;;
        *)
            run_once
            ;;
    esac
}

main "$@"
