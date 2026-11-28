#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#define MAX_STACK 100

// Stack definition
char* stack[MAX_STACK];
int top = -1;

void push(char* val) {
    if (top < MAX_STACK - 1) {
        stack[++top] = val;
    }
}

char* pop() {
    if (top >= 0) {
        return stack[top--];
    }
    return NULL;
}

// Function to check if a symbol is a Non-Terminal
int is_non_terminal(char* symbol) {
    return (strcmp(symbol, "S") == 0 || strcmp(symbol, "A") == 0 || strcmp(symbol, "B") == 0);
}

// RR(1) Parsing Table Lookup mapping (NonTerminal, Terminal) -> Production Index
// Grammar:
// 0: S -> A B
// 1: A -> a
// 2: A -> epsilon
// 3: B -> b
int get_production(char* nt, char* terminal) {
    if (strcmp(nt, "S") == 0 && (strcmp(terminal, "a") == 0 || strcmp(terminal, "b") == 0)) {
        return 0; // S -> A B
    }
    if (strcmp(nt, "A") == 0 && strcmp(terminal, "a") == 0) {
        return 1; // A -> a
    }
    if (strcmp(nt, "A") == 0 && strcmp(terminal, "b") == 0) {
        return 2; // A -> epsilon
    }
    if (strcmp(nt, "B") == 0 && strcmp(terminal, "b") == 0) {
        return 3; // B -> b
    }
    return -1; // Error
}

int main() {
    char input_line[256];
    char* tokens[MAX_STACK];
    int num_tokens = 0;

    // Take input from user
    printf("Enter input tokens separated by space (e.g., a b): ");
    if (fgets(input_line, sizeof(input_line), stdin) == NULL) {
        return 1;
    }

    // Remove trailing newline character from input
    input_line[strcspn(input_line, "\r\n")] = 0;

    // Prepend '$' as the beginning-of-input marker
    tokens[0] = "$";
    num_tokens = 1;

    // Tokenize the user input string by spaces
    char* token = strtok(input_line, " ");
    while (token != NULL && num_tokens < MAX_STACK) {
        tokens[num_tokens++] = token;
        token = strtok(NULL, " ");
    }

    int input_ptr = num_tokens - 1; // Start from rightmost token

    // Initialize stack: bottom has '$', top has start symbol 'S'
    push("$");
    push("S");

    printf("\n%-30s %-30s %s\n", "Stack", "Remaining Input", "Action");
    printf("--------------------------------------------------------------------------------\n");

    while (top >= 0) {
        // Build current stack string for display
        char stack_str[200] = "";
        for (int i = 0; i <= top; i++) {
            strcat(stack_str, stack[i]);
            if (i < top) strcat(stack_str, " ");
        }

        // Build current input string for display
        char input_str[200] = "";
        for (int i = 0; i <= input_ptr; i++) {
            strcat(input_str, tokens[i]);
            if (i < input_ptr) strcat(input_str, " ");
        }
        if (input_ptr < 0) strcpy(input_str, "$");

        char* current_top = pop();
        char* current_input = (input_ptr >= 0) ? tokens[input_ptr] : "$";

        // Case 1: Top of stack is a Terminal or '$'
        if (!is_non_terminal(current_top)) {
            if (strcmp(current_top, current_input) == 0) {
                printf("%-30s %-30s Match '%s'\n", stack_str, input_str, current_top);
                input_ptr--;
                if (strcmp(current_top, "$") == 0 && input_ptr < 0) {
                    printf("--------------------------------------------------------------------------------\n");
                    printf("\nParsing Successful!\n");
                    return 0;
                }
            } else {
                printf("%-30s %-30s Error: Mismatch '%s' vs '%s'\n", stack_str, input_str, current_top, current_input);
                printf("\nParsing Failed!\n");
                return 0;
            }
        } 
        // Case 2: Top of stack is a Non-Terminal
        else {
            int prod = get_production(current_top, current_input);
            if (prod == 0) {
                printf("%-30s %-30s Output %s -> A B\n", stack_str, input_str, current_top);
                push("A");
                push("B");
            } else if (prod == 1) {
                printf("%-30s %-30s Output %s -> a\n", stack_str, input_str, current_top);
                push("a");
            } else if (prod == 2) {
                printf("%-30s %-30s Output %s -> epsilon\n", stack_str, input_str, current_top);
            } else if (prod == 3) {
                printf("%-30s %-30s Output %s -> b\n", stack_str, input_str, current_top);
                push("b");
            } else {
                printf("%-30s %-30s Error: No table entry for (%s, %s)\n", stack_str, input_str, current_top, current_input);
                printf("\nParsing Failed!\n");
                return 0;
            }
        }
    }

    if (input_ptr < 0) {
        printf("\nParsing Successful!\n");
    } else {
        printf("\nParsing Failed!\n");
    }

    return 0;
}