import os
import json
import torch
import torch.nn as nn
import numpy as np
from PIL import Image
from torchvision import models, transforms

# ==========================
# CONFIG
# ==========================
OUTPUT_DIR = r"D:\Vidit-Main\BITS\FPGA Hackathon2\outputs"
FPGA_EXPORT_DIR = os.path.join(OUTPUT_DIR, "fpga_export")
MODEL_PATH = os.path.join(OUTPUT_DIR, "best_model.pth")
TEST_IMAGE_PATH = "D:\Vidit-Main\BITS\FPGA Hackathon2\\test_leaf.JPG"

IMAGE_SIZE = 128
NUM_CLASSES = 6
SCALE_FACTOR = 127

os.makedirs(FPGA_EXPORT_DIR, exist_ok=True)
DEVICE = torch.device("cpu")

# ==========================
# LOAD MODEL
# ==========================
model = models.mobilenet_v3_small(weights=None)
in_features = model.classifier[3].in_features
model.classifier[3] = nn.Linear(in_features, NUM_CLASSES)
model.load_state_dict(torch.load(MODEL_PATH, map_location=DEVICE))
model.eval()

# ==========================
# HELPER FUNCTIONS
# ==========================
def quantize_tensor(tensor, scale=SCALE_FACTOR):
    tensor = tensor.detach().cpu().numpy()
    max_val = np.max(np.abs(tensor))
    if max_val == 0:
        max_val = 1.0
    tensor_q = np.round((tensor / max_val) * scale).astype(np.int8)
    return tensor_q, max_val

def write_verilog_rom_8bit(filename, module_name, values):
    with open(filename, "w") as f:
        f.write(f"module {module_name}(\n")
        f.write("    input [15:0] addr,\n")
        f.write("    output reg [7:0] data\n")
        f.write(");\n\n")
        f.write("always @(*) begin\n")
        f.write("    case(addr)\n")
        for i, val in enumerate(values):
            val_u8 = np.uint8(val).item()
            f.write(f"        16'd{i}: data = 8'd{val_u8};\n")
        f.write("        default: data = 8'd0;\n")
        f.write("    endcase\n")
        f.write("end\n\n")
        f.write("endmodule\n")

def write_verilog_rom_16bit(filename, module_name, values):
    with open(filename, "w") as f:
        f.write(f"module {module_name}(\n")
        f.write("    input [15:0] addr,\n")
        f.write("    output reg [15:0] data\n")
        f.write(");\n\n")
        f.write("always @(*) begin\n")
        f.write("    case(addr)\n")
        for i, val in enumerate(values):
            val_i16 = int(val)
            if val_i16 < 0:
                val_i16 = (1 << 16) + val_i16
            f.write(f"        16'd{i}: data = 16'd{val_i16};\n")
        f.write("        default: data = 16'd0;\n")
        f.write("    endcase\n")
        f.write("end\n\n")
        f.write("endmodule\n")

# ==========================
# EXPORT FIRST CONV WEIGHTS
# ==========================
first_conv = model.features[0][0].weight
conv_q, conv_scale = quantize_tensor(first_conv)
conv_flat = conv_q.flatten()

write_verilog_rom_8bit(
    os.path.join(FPGA_EXPORT_DIR, "weight_rom.v"),
    "weight_rom",
    conv_flat
)

print("Exported first convolution weights.")

# ==========================
# EXPORT CONV BIAS
# ==========================
conv_bias = np.zeros(16, dtype=np.int16)

write_verilog_rom_16bit(
    os.path.join(FPGA_EXPORT_DIR, "bias_rom.v"),
    "bias_rom",
    conv_bias
)

print("Exported bias ROM.")

# ==========================
# EXPORT REAL FC WEIGHTS + BIASES
# ==========================
fc_weight = model.classifier[3].weight   # [6, in_features]
fc_bias = model.classifier[3].bias       # [6]

fc_w_q, fc_w_scale = quantize_tensor(fc_weight)
fc_b_q, fc_b_scale = quantize_tensor(fc_bias)

# IMPORTANT:
# For this FPGA prototype, we only use the FIRST feature weight from each class
# because current FPGA datapath only has one simplified feature input (pool_out)
fc_weight_first = fc_w_q[:, 0]   # shape [6]
fc_bias_first = fc_b_q           # shape [6]

write_verilog_rom_8bit(
    os.path.join(FPGA_EXPORT_DIR, "fc_weight_rom.v"),
    "fc_weight_rom",
    fc_weight_first
)

write_verilog_rom_16bit(
    os.path.join(FPGA_EXPORT_DIR, "fc_bias_rom.v"),
    "fc_bias_rom",
    fc_bias_first
)

print("Exported REAL FC weight ROM and bias ROM.")

# ==========================
# EXPORT TEST IMAGE
# ==========================
transform = transforms.Compose([
    transforms.Resize((IMAGE_SIZE, IMAGE_SIZE)),
    transforms.ToTensor()
])

if not os.path.exists(TEST_IMAGE_PATH):
    raise FileNotFoundError(f"Test image not found: {TEST_IMAGE_PATH}")

image = Image.open(TEST_IMAGE_PATH).convert("RGB")
image_tensor = transform(image)
image_np = image_tensor.numpy()

gray = np.mean(image_np, axis=0)
gray_q = np.round(gray * 255).astype(np.uint8)

gray_flat = gray_q.flatten()[:256]

write_verilog_rom_8bit(
    os.path.join(FPGA_EXPORT_DIR, "image_rom.v"),
    "image_rom",
    gray_flat
)

print("Exported image ROM.")

# ==========================
# SAVE META
# ==========================
meta = {
    "conv_scale": float(conv_scale),
    "fc_weight_scale": float(fc_w_scale),
    "fc_bias_scale": float(fc_b_scale),
    "image_size": IMAGE_SIZE
}

with open(os.path.join(FPGA_EXPORT_DIR, "scales.json"), "w") as f:
    json.dump(meta, f, indent=4)

print("\nFPGA export complete.")
print(f"Files saved in: {FPGA_EXPORT_DIR}")