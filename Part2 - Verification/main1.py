#------------------  AYHAM RABAH   - 324298298 ------------------------
#------------------  AHMAD AGBARIA - 208261958 ------------------------
import random
import numpy as np
import struct
def generate_random_matrix(rows, cols, bits=8):
    return [[random.randint(-128, 127) for _ in range(cols)] for _ in range(rows)]

def calculate_matrix_c(matrixA, matrixB, matrixC):
    # Calculate A*B
    AB_result = np.matmul(matrixA, matrixB)
    # Add AB_result to matrixC considering its size
    rows, cols = AB_result.shape
    matrixC[:rows, :cols] += AB_result
    return matrixC



def write_matrices_to_file(matrixA, matrixB, filename):
    with open(filename, 'a') as file:
        # Write dimensions
        file.write(f"{len(matrixA)} {len(matrixA[0])} {len(matrixB[0])}\n")

        # Write matrix A
        for row in matrixA:
            binary_row = ''.join(format(element & 0xFF, '08b') for element in row)
            file.write(binary_row + '\n')

        # Write matrix B
        for col in range (len (matrixB[0])):
            binary_col = ''.join(format(matrixB[row][col] & 0xFF, '08b') for row in range(len(matrixB)))
            file.write(binary_col+ '\n')

def write_matrix_c_to_file(matrixC, filename):
    with open(filename, 'a') as file:
        for row in matrixC:
            for element in row:
                binary_representation = format (element & 0xFFFFFFFF, '032b')
                file.write (binary_representation + '\n')

def print_matrix(matrix):
    for row in matrix:
        print(" ".join("{:12d}".format(element) for element in row))

if __name__ == "__main__":
    # Create a 4x4 matrix C initialized with zeros
    matrixC = np.zeros((4, 4), dtype=int)

    for _ in range(5000):  # Repeat the process three times
        # Generate random matrices A and B with 8-bit elements
        n = random.randint(4, 4)
        k = random.randint(4, 4)
        m = random.randint(4, 4)
        matrixA = np.array(generate_random_matrix(n, k, bits=8))
        matrixB = np.array(generate_random_matrix(k, m, bits=8))

        # Print matrices A and B to the terminal
        print("Matrix A:")
        print_matrix(matrixA)
        print("Matrix B:")
        print_matrix(matrixB)

        # Update matrix C with A*B
        matrixC = calculate_matrix_c(matrixA, matrixB, matrixC)
        write_matrices_to_file (matrixA, matrixB, "matricesABN.txt")
        write_matrix_c_to_file(matrixC, "result_matrixN.txt")

        # Print the result matrix to the terminal
        print("Result Matrix:")
        print_matrix(matrixC)

    # Write the result matrix to a file
































