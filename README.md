# 简单 16 位处理器（Verilog / Quartus）

《可编程逻辑器件原理与应用》课程设计：用 HDL 设计一个带总线结构的简单处理器，并完成功能仿真与 FPGA 下板验证。

- 器件：Altera Cyclone IV E **EP4CE40F23C8**
- 工具：Quartus II 13.1（工程文件 `sim.qpf` / `sim.qsf`）+ ModelSim / Quartus 自带仿真
- 语言：Verilog-2001
- 时钟：板载 50 MHz

在指导书基础结构（8 个通用寄存器 + 复用器 + 加法器 + 计数器 + 控制单元）之上，本设计做了三点扩展：**ALU 增加按位与/或**、**8 个寄存器全部引出并可用按键切换显示**、**12 位拨码 + 8 位数码管的上板接口**。

## 1. 处理器结构

```text
                 ┌────────────────┐
   DIN[15:0] ───▶│                │
   R0..R7 ──────▶│    Bus Mux     │───▶ Bus_line[15:0]
   G_reg ───────▶│  (10 选 1)     │
                 └───────┬────────┘
                         │ Bus_line
        ┌────────────────┼─────────────────┐
        │                │                 │
   ┌────▼────┐      ┌────▼─────┐     ┌─────▼──────┐
   │ R0..R7  │      │  A_reg   │     │   ALU      │
   │ 16bit×8 │      └────┬─────┘     │ + − & |    │
   └────┬────┘           │           └─────┬──────┘
        │                └───────▶ A        │
        │                                   ▼
        │                            ┌────────────┐
        └──── 载入 ◀───────────────  │   G_reg    │
                                      └────────────┘
   ┌──────────────┐   ┌──────────────┐      ▲
   │  IR_reg(9)   │──▶│ control_unit │──────┘ 各使能信号
   └──────▲───────┘   └──────▲───────┘
          │ DIN[15:7]        │
                     ┌──────┴───────┐
                     │ step_counter │  2 bit，T0~T3
                     └──────────────┘
```

数据通路为单总线结构：任何时刻只有一个源驱动总线，目标寄存器在时钟上升沿按使能信号锁存。

## 2. 指令集

指令为 **9 位编码 `IIIXXXYYY`**，取自 `DIN[15:7]`：`III` = 操作码，`XXX` = Rx，`YYY` = Ry。

| 操作码 III | 助记符 | 功能 | 执行拍 |
| --- | --- | --- | --- |
| `000` | `mv Rx, Ry` | Rx ← Ry | T1 |
| `001` | `mvi Rx, #D` | Rx ← DIN（立即数随后由 16 位 DIN 输入） | T1 |
| `010` | `add Rx, Ry` | Rx ← Rx + Ry | T1 ~ T3 |
| `011` | `sub Rx, Ry` | Rx ← Rx − Ry | T1 ~ T3 |
| `100` | `and Rx, Ry` | Rx ← Rx & Ry（扩展指令） | T1 ~ T3 |
| `101` | `or Rx, Ry` | Rx ← Rx \| Ry（扩展指令） | T1 ~ T3 |

其中 `add`/`sub`/`and`/`or` 共用同一套多拍时序，`ALU_op = 00/01/10/11` 选择运算。

### 控制信号时序

| 节拍 | mv | mvi | add / sub / and / or |
| --- | --- | --- | --- |
| T0 | `IRin` | `IRin` | `IRin` |
| T1 | `RYout, RXin, Done` | `DINout, RXin, Done` | `RXout, Ain` |
| T2 | — | — | `RYout, Gin` + `ALU_op` |
| T3 | — | — | `Gout, RXin, Done` |

- `step_counter`：`cnt_en = run & ~Done`，`cnt_clear = ~run`，因此 `Done` 拉高后节拍停在当前拍，`run` 撤销后计数清零。
- 例：`DIN = 16'h2000` → `001 000 000` → `mvi R0, #D`；随后 `DIN = 16'h0005` 即把 5 写入 R0。

## 3. 模块清单

| 文件 | 模块 | 说明 |
| --- | --- | --- |
| `simple_cpu.v` | `simple_cpu` | 处理器内核顶层：例化 8 个寄存器、A/G、IR、总线复用器、ALU、节拍计数器、控制单元 |
| `control_unit.v` | `control_unit` | 组合逻辑译码，按 `opcode + step` 产生全部使能信号与 `Done` |
| `alu.v` | `alu` | 16 位加 / 减 / 与 / 或，由 `ALU_op[1:0]` 选择 |
| `bus_mux.v` | `bus_mux` | 10 选 1 总线复用器（R0~R7、G、DIN） |
| `regn.v` | `regn` | 参数化 N 位寄存器（同步复位 + 载入使能），供 R0~R7 / A / G / IR 复用 |
| `step_counter.v` | `step_counter` | 2 位节拍计数器，产生 T0~T3 |
| `cpu_hardware_top.v` | `cpu_hardware_top` | 上板顶层：按键消抖、拨码拼 DIN、数码管动态扫描 |
| `key_debounce.v` | `key_debounce` | 20 ms 按键消抖（50 MHz 下计数 100 万） |
| `seg8_display.v` | `seg8_display` | 8 位数码管动态扫描驱动（左右各一个 16 位值，1 kHz 刷新），由 `cpu_hardware_top` 例化 |

## 4. 功能仿真

工程中的 `simple_cpu.vwf` 为 Quartus 波形文件，仿真波形可复现指导书中的执行序列：

| 时间 | 指令 | 说明 |
| --- | --- | --- |
| 30 ns | `mvi R0, #D`（`DIN = 2000H`，D = 5） | 50 ns 上升沿写入 R0 |
| 90 ns | `mv R1, R0` | R1 ← R0 |
| 110 ns | `add R0, R1` | R0 ← R0 + R1 |
| 190 ns | `sub R0, R0` | R0 ← 0 |

仿真步骤：Quartus 中打开 `sim.qpf` → Processing → Start → Start Analysis & Elaboration → Tools → Run Simulation Tool → RTL Simulation（或 ModelSim 加载 `simulation/qsim/sim.do`）。

项目当前 `TOP_LEVEL_ENTITY = simple_cpu`（纯功能仿真用）；下板时改为 `cpu_hardware_top` 再全编译。

## 5. 上板验证

上板顶层 `cpu_hardware_top` 的端口与引脚（`sim.qsf` 已给出约束）：

| 信号 | 引脚 | 说明 |
| --- | --- | --- |
| `clk` | G1 | 50 MHz 时钟 |
| `key_resetn` | T4 | 复位按键 |
| `key_run` | P3 | 运行按键（按下使 `run = 1`） |
| `sw_din15..din4` | W6, Y4, U7, V3, P5, AB12, V7, V6, R5, T5, P4, AA11 | 12 位拨码，拼接为 `DIN[15:4]`，`DIN[3:0] = 0` |
| `sw_key1/2/3` | B12 / B11 / V4 | 显示切换：R0-R1（默认）/ R2-R3 / R4-R5 / R6-R7 |
| `seg[7:0]` | T13, R14, R15, P16, N16, H16, H14, H15 | 共阴数码管段码（`seg[7]` 恒 0） |
| `digit_sel[2:0]` | R16, P17, N17 | 3-8 译码位选 |

显示逻辑：8 位数码管由 `seg8_display` 统一扫描（位扫描 1 kHz，整帧约 125 Hz），左右两组各显示一个 16 位寄存器的 4 位十六进制数；按键 1/2/3 切换显示的寄存器对。

## 6. 注意事项

1. 仓库不含 `db/`、`incremental_db/`、`output_files/`、`simulation/` 等编译产物和 `*.bak` 备份，克隆后需重新全编译。
2. 拨码只有 12 位，`DIN[3:0]` 固定为 0，因此立即数只能输入 16 的倍数；若需完整 16 位，可把 `sw_key` 改为拨码或改用串行输入。
3. `sim.qsf` 的 `TOP_LEVEL_ENTITY` 保持为 `simple_cpu`（配合 `simple_cpu.vwf` 做功能仿真）。上板前需在 Assignments → Device → 顶层实体中改为 `cpu_hardware_top`，否则引脚约束对不上、生成的 `sof` 无法在板上运行。
4. `Bus_line`、`IR_reg` 为 `simple_cpu` 内部调试节点，不再作为端口引出，功能仿真时仍可在波形窗口中直接添加观察。

## 7. 文件说明

```text
.
├── alu.v                 16 位 ALU（+ - & |）
├── bus_mux.v             总线复用器
├── control_unit.v        控制单元
├── regn.v                参数化寄存器
├── step_counter.v        2 位节拍计数器
├── simple_cpu.v          处理器内核顶层
├── cpu_hardware_top.v    上板顶层（消抖 + 拨码 + 数码管）
├── key_debounce.v        按键消抖
├── seg8_display.v        数码管扫描驱动
├── sim.qpf                Quartus 工程
├── sim.qsf                引脚与器件约束
├── sim.qws                工程工作区
└── simple_cpu.vwf         仿真波形
```

## 8. 参考资料

1. 《可编程逻辑器件原理与应用》课程设计指导书——简单处理器的设计与实现（林金阳）。
2. B. Razavi. 数字集成电路：电路、系统与设计.
3. Altera Cyclone IV E 器件手册；Quartus II 13.1 使用手册.
