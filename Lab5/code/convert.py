input_file = 'temp.mem'
output_file = 'ram.mem'

with open(input_file, 'r') as infile:
    data = []  # List to store data temporarily

    # Skip the first line
    next(infile)

    for line in infile:
        line = line.strip()
        data.extend(line.split())

with open(output_file, 'w') as outfile:
    # Write the header
    outfile.write(f'@00000000\n')

    # Write any remaining data after the loop
    if data:
        for i in range(0, len(data), 4):
            word = ''.join(data[i:i+4][::-1]).upper()
            outfile.write(f'{word}\n')
