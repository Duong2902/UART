#include <stdio.h>
#include <stdint.h>
#include <string.h>

int main() {
    FILE *fin = fopen("input.txt", "r"); 
    FILE *fout = fopen("golden_output.txt", "w");
    uint8_t data;

    if (fin == NULL|| fout == NULL) {
        perror("Failed to open file");
        return 1;
    }

   while (fscanf(fin, "%hhu", &data) != EOF) {
        // start_bit
        fprintf(fout, "0");
        
        // Data bits (LSB first)
        for (int i = 0; i < 8; i++) {
            fprintf(fout, "%d", (data >> i) & 0x01);
        }
        
        // Even parity bit
        uint8_t parity = 0;
        for (int i = 0; i < 8; i++) {
            parity ^= (data >> i) & 1;
        }
        fprintf(fout, "%d", parity);
        //stop_bit
        fprintf(fout,"1\n");
    }
    
    fclose(fin);
    fclose(fout);
    
    printf("Golden output generated successfully.\n");
    return 0;
}
