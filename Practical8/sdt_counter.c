#include <stdio.h>
#include <string.h>

// Function to translate and count substrings matching pattern a(a|b)*c+(a|b)*b[cite: 2]
int count_pattern_matches(char *s) {
    int count = 0;
    int len = strlen(s);

    printf("Matched Substrings:\n");
    for (int i = 0; i < len; i++) {
        // Pattern must start with 'a'
        if (s[i] == 'a') {
            int j = i + 1;
            
            // 1. Match zero or more 'a' or 'b' characters: (a|b)*
            while (j < len && (s[j] == 'a' || s[j] == 'b')) {
                j++;
            }
            
            // 2. Must be followed by one or more 'c' characters: c+
            if (j < len && s[j] == 'c') {
                while (j < len && s[j] == 'c') {
                    j++;
                }
                
                // 3. Match trailing part ending in 'b': (a|b)*b
                int best_end = -1;
                for (int k = j; k < len; k++) {
                    if (s[k] == 'b') {
                        int valid = 1;
                        for (int m = j; m <= k; m++) {
                            if (s[m] != 'a' && s[m] != 'b') {
                                valid = 0;
                                break;
                            }
                        }
                        if (valid) {
                            best_end = k;
                            break; // Found the valid ending 'b' for this pattern match
                        }
                    } else if (s[k] != 'a' && s[k] != 'b') {
                        break;
                    }
                }
                
                // If a valid pattern match is completed
                if (best_end != -1) {
                    count++;
                    printf(" - ");
                    for (int x = i; x <= best_end; x++) {
                        putchar(s[x]);
                    }
                    printf(" (at index %d)\n", i);
                }
            }
        }
    }
    return count;
}

int main() {
    // Example input string from the practical assignment specification[cite: 2]
    char input[] = "abbcabcababc";

    printf("Input String : %s\n", input);
    printf("Pattern      : a(a|b)*c+(a|b)*b[cite: 2]\n");

    int total_count = count_pattern_matches(input);

    printf("Translation  : %d[cite: 2]\n", total_count);

    return 0;
}