import math

def float_to_fixed(value, integer_bits, fractional_bits):
    # 定义定点数位宽
    scale_factor = 1 << fractional_bits
    # 转换为定点数
    fixed_value = int(round(value * scale_factor))
    return fixed_value

def to_twos_complement(value, bits):
    # 将值转换为指定位宽的补码格式
    if value < 0:
        value = (1 << bits) + value
    return value & ((1 << bits) - 1)

def cos_fixed_point(N, integer_bits=8, fractional_bits=16):
    if N <= 0:
        raise ValueError("N must be greater than 0")

    total_bits = integer_bits + fractional_bits
    result = []
    for k in range(N):
        # 计算 cos(2πk/N)
        cos_value = -math.sin(2 * math.pi * k / N)
        # 转换为定点数
        fixed_value = float_to_fixed(cos_value, integer_bits, fractional_bits)
        # 转换为补码形式
        twos_complement_value = to_twos_complement(fixed_value, total_bits)
        result.append(twos_complement_value)
    return result

# 设置测试值代替用户输入
N = 512  # 示例值，可根据需要修改
try:
    if N <= 0:
        raise ValueError("N must be a positive integer.")

    # 输出结果
    fixed_point_values = cos_fixed_point(N)
    print("Fixed-point values (8Q16, two's complement):")
    for value in fixed_point_values:
        print(hex(value)[2:].zfill(6))
except ValueError as e:
    print(f"Invalid input: {e}")

