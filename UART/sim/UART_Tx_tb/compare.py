def read_golden_bits(filename):
    golden_bits = []
    with open(filename, 'r') as f:
        for line in f:
            line = line.strip()
            if len(line) == 11 and all(c in '01' for c in line):
                golden_bits.append(line)
    return golden_bits

def read_output_bits(filename):
    output_bits = []
    with open(filename, 'r') as f:
        for line in f:
            line = line.strip().replace("Serial_out=", "")
            if line in ['0', '1']:
                output_bits.append(line)
    return output_bits

def compare_outputs(golden_file, output_file):
    golden = read_golden_bits(golden_file)
    output = read_output_bits(output_file)

    error_count = 0
    output_idx = 0

    for i, golden_word in enumerate(golden):
        if output_idx + 11 > len(output):
            print(" Output file kết thúc sớm tại golden index:", i)
            break

        output_word = ''.join(output[output_idx : output_idx + 11])
        for j in range(11):
            if golden_word[j] != output_word[j]:
                error_count += 1
        output_idx += 11

    print(" DONE.")
    if error_count == 0:
        print(" No errors. Files match.")
    else:
        print(f" Total bit mismatches: {error_count}")

compare_outputs(
    "C:/Users/user/OneDrive/Documents/EDABK/SoC/UART/UART_Tx/golden_output.txt",
    "C:/Users/user/OneDrive/Documents/EDABK/SoC/UART/UART_Tx/output.txt"
)
