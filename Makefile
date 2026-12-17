CC = clang
ASFLAGS = -arch arm64
SRCS = src/main.s src/compiler.s src/hl.s src/vm.s src/utils.s src/repl.s
TARGET = bitc

all: $(TARGET)

$(TARGET): $(SRCS) src/defs.inc
	$(CC) $(ASFLAGS) -o $(TARGET) $(SRCS)

test: $(TARGET)
	./$(TARGET) examples/demo.bit
	./$(TARGET) examples/ai_demo.bit
	./$(TARGET) examples/func_demo.bit
	./$(TARGET) examples/modern.bit
	./$(TARGET) examples/neural_layer.bit
	./$(TARGET) examples/tensor_pool.bit
	./$(TARGET) examples/algo_demo.bit
	./$(TARGET) examples/full_demo.bit
	./$(TARGET) examples/mega_demo.bit
	./$(TARGET) examples/algo2_demo.bit
	./$(TARGET) examples/argmax_demo.bit
	./$(TARGET) examples/knn_vget_demo.bit
	./$(TARGET) examples/tinyml_ai.bit
	./$(TARGET) examples/quantized_simd_demo.bit
	./$(TARGET) examples/mobilenet_ai_demo.bit
	./$(TARGET) examples/bnn_simd_demo.bit
	./$(TARGET) examples/gap_hardsig_demo.bit
	./$(TARGET) examples/fused_mac_demo.bit
	./$(TARGET) examples/csv_analyzer.bit examples/sample_metrics.csv
	./$(TARGET) -r out.bin examples/sample_metrics.csv

clean:
	rm -f $(TARGET) out.bin *.o

.PHONY: all test clean
