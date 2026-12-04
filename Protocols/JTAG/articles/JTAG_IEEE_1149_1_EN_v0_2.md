# JTAG: Architecture of the Test Access Interface for Digital Systems

**Engineering and technical review.** IEEE 1149.1, the TAP state machine, boundary scan, scan-register chains, device identification, debugging, and programming.
**Author:** A. A. Malachevsky (Malachevsky, A. A.)
**Affiliation:** Independent Researcher
**ORCID:** https://orcid.org/0009-0008-6009-3196
**Research materials:** https://github.com/AIDevelopersMonster
**Version:** 0.2 | **Date:** December 4, 2026 | **Language:** English.

## Abstract

JTAG (Joint Test Action Group) is examined as an architecture for test access to digital integrated circuits, rather than as a universal command to "flash a microcontroller." The article explains the original goal of testing PCB interconnects by boundary scan; the electrical interface and signal timing; the 16-state Test Access Port (TAP) controller; the selection of instruction and data registers (IR and DR); and the behavior of BYPASS, IDCODE, SAMPLE/PRELOAD, and EXTEST. Multidevice scan chains, identification, BSDL and SVF, and the relationship between JTAG and internal CPU-debug and FPGA-configuration mechanisms are discussed. A comparative account covers JTAG usage in AMD/Xilinx, Altera, Lattice, Gowin, Microchip, ST, NXP, and Espressif ecosystems, including processor and FPGA SoCs. The paper distinguishes standardized operation from vendor-specific features, identifies the conditions required for reproducible measurements, addresses incorrect pinouts and output-driving hazards, and surveys the IEEE 1149.x and IEEE 1687 extensions. It shows why meaningful JTAG testing requires the TAP state, electrical parameters, and actual scan-chain topology to be considered together.

**Keywords:** JTAG; IEEE 1149.1; boundary scan; TAP; TCK; TMS; TDI; TDO; IDCODE; BSDL; SVF; FPGA; MCU; SoC; CoreSight; RISC-V; embedded debugging.

## 1. Purpose, Scope, and Origin of the Standard

The original engineering difficulty was that increasing assembly density made it progressively harder to contact every PCB net with a physical test probe. High-pin-count packages, multilayer boards, and hidden interconnects reduced the effectiveness of contact-based in-circuit testing alone. Boundary scan addressed this problem by placing observation and control cells inside each integrated circuit, between the functional logic and package pins. A small external port could then exercise and observe connections without a separate probe on every trace. [1], [3]

This approach led to IEEE 1149.1, the *Test Access Port and Boundary-Scan Architecture* standard. In common usage, "JTAG" refers both to the interface with four principal signals and to the wider set of tools that communicate through it. The distinction matters: the standard defines a test-access mechanism and architecture, whereas Flash-memory access, CPU halt control, or FPGA configuration may employ vendor-specific instructions and internal registers. [1], [5]

Status of the standards as of December 4, 2026: IEEE 1149.1-2013 was published on May 13, 2013 and assigned *Inactive-Reserved* status by IEEE on March 21, 2024. The P1149.1 revision project has *Active PAR* status; it must not be presented as an already approved replacement standard. In the following discussion, "IEEE 1149.1" designates the basic architecture subject to this revision history. [1], [2]

**Engineering boundary:** detecting a device over JTAG does not imply the ability to read protected memory, alter configuration bits, or perform hardware debugging. Each such operation requires an explicitly supported target-side capability and compatible host tooling.

## 2. A Layered View of JTAG Communication

A useful model separates several levels: a computer application requests an operation; an adapter translates it into signal sequences; the on-chip TAP controller selects a register; and standard or proprietary circuits implement the requested function. A fault at one level does not establish a fault at the others.

[[FIG:layers|Figure 1. The JTAG access layers: host software, adapter, physical JTAG lines, TAP, and functional registers.]]

The TAP comprises synchronous TCK, TMS, TDI, and TDO signals and an optional TRST* reset input. The USB, Ethernet, or other host-to-adapter connection is not specified by IEEE 1149.1. The same software may drive various physical adapters, while a given adapter may communicate with different targets using JTAG or a separate physical protocol. [5], [12]

| Signal | Direction at the target | Function |
|---|---|---|
| TCK | Input | Clock for the TAP controller and scan shift registers. |
| TMS | Input | Selects the next TAP state. |
| TDI | Input | Serial input for instructions and data. |
| TDO | Output | Serial data output; often high impedance outside relevant states. |
| TRST* / nTRST | Optional input | Asynchronously resets TAP test logic; distinct from system RESET. |
| SRST / nRESET | Not a mandatory 1149.1 TAP signal | System reset; implementation and wiring are board-dependent. |

**Electrical qualification.** Signal names alone do not specify 1.8/2.5/3.3/5 V logic levels, permissible TCK frequency, connector pinout, or whether the adapter supplies target power. These parameters must be obtained from the relevant device data sheets, schematics, and adapter documentation. [6]

## 3. Signal Timing

TMS and TDI must meet setup and hold requirements relative to the active TCK edge. In conventional IEEE 1149.1 operation, TMS and TDI are sampled on the rising edge of TCK; TDO changes relative to the falling edge. This separation reduces race conditions when devices are connected in series. Neither a universal minimum TCK period nor a universal TDO propagation delay can replace implementation- and interconnect-specific timing requirements. [1], [4]

[[FIG:timing|Figure 2. Conceptual JTAG timing: TMS/TDI are valid at rising TCK edges and TDO changes after falling edges. Not to scale.]]

In Shift-IR or Shift-DR, each useful TCK cycle normally shifts one bit through the selected register. A bit observed at TDO may have entered the scan chain many clock cycles earlier; the delay is determined by the selected chain length. Reading an IDCODE therefore requires more than inspecting a static TDO level: the prescribed number of bits must be shifted in the correct TAP state.

## 4. The TAP Controller: Complete State Control Through TMS

The TAP controller is a finite-state machine with 16 states. At each rising edge of TCK, the next state is determined from the current state and TMS. One branch handles the instruction register (IR); the other handles the selected data register (DR). Capture states load a parallel value into a scan register, Shift states perform serial transfer, and Update states latch a received value for functional use. The precise effects of individual registers depend on the selected instruction. [5], [6]

[[FIG:tap_paths|Figure 3. Principal IR and DR scan paths; after Update the TAP returns to Run-Test/Idle or Select-DR-Scan. Table 2 gives the full state transition function.]]

| Current state | TMS = 0 | TMS = 1 |
|---|---|---|
| Test-Logic-Reset | Run-Test/Idle | Test-Logic-Reset |
| Run-Test/Idle | Run-Test/Idle | Select-DR-Scan |
| Select-DR-Scan | Capture-DR | Select-IR-Scan |
| Capture-DR | Shift-DR | Exit1-DR |
| Shift-DR | Shift-DR | Exit1-DR |
| Exit1-DR | Pause-DR | Update-DR |
| Pause-DR | Pause-DR | Exit2-DR |
| Exit2-DR | Shift-DR | Update-DR |
| Update-DR | Run-Test/Idle | Select-DR-Scan |
| Select-IR-Scan | Capture-IR | Test-Logic-Reset |
| Capture-IR | Shift-IR | Exit1-IR |
| Shift-IR | Shift-IR | Exit1-IR |
| Exit1-IR | Pause-IR | Update-IR |
| Pause-IR | Pause-IR | Exit2-IR |
| Exit2-IR | Shift-IR | Update-IR |
| Update-IR | Run-Test/Idle | Select-DR-Scan |

A TAP reset can be obtained by holding TMS = 1 for at least five consecutive TCK cycles. This brings the state machine to Test-Logic-Reset from any initial state, without requiring TRST*. Resetting TAP logic must not be confused with resetting the CPU or erasing on-chip memory. [4], [6]

Starting from Run-Test/Idle, the TMS sequence `1, 0, 0` enters Shift-DR; `1, 1, 0, 0` enters Shift-IR. In either case, the last data bit is shifted while TMS = 1 to enter Exit1. A further TMS = 1 advances to Update; TMS = 0 then returns to Run-Test/Idle. Mishandling the **final shift bit** is a common error in hand-built TCK/TMS generators.

## 5. Instruction and Data Registers

The IR selects the data register placed between TDI and TDO when the DR branch is active. IR width may differ between devices and is typically documented in BSDL or a device data sheet. DR length is not fixed either: depending on the active instruction, the register may be a one-bit BYPASS register, a 32-bit identification register, a boundary-scan register hundreds of bits long, or a specialized debug register. [3], [5]

At Capture-IR, the two least significant IR bits capture the fixed `01` pattern (the least significant bit is one); the remaining bits may be defined by the IC designer. This invariant provides a way to check an IR chain independently of vendor-specific instruction encodings. A newly shifted instruction becomes effective after Update-IR, not while its bits are being entered. [1], [5]

| Instruction | Primary purpose | Important limitation |
|---|---|---|
| BYPASS | Routes data through a short DR. | Provides a one-bit bypass register; instruction code is all ones over the IR width. |
| SAMPLE/PRELOAD | Samples pin values and preloads the boundary register. | Does not by itself authorize arbitrary driving of external pins. |
| EXTEST | Tests external interconnects using boundary cells. | May drive pins; use only after checking electrical connections. |
| IDCODE | Reads a component identification code. | Not present in every TAP implementation; the register is 32 bits when provided. |
| HIGHZ | Places certain outputs in a high-impedance state. | Optional instruction; verify support and effect for the device. |
| CLAMP | Holds preloaded output conditions during bypass scans. | Optional and may actively affect external circuits. |

BYPASS, SAMPLE/PRELOAD, and EXTEST are fundamental boundary-scan instructions. Their names do not establish numerical opcodes for a target: EXTEST and SAMPLE/PRELOAD encodings must be taken from its implementation description. IDCODE, HIGHZ, and CLAMP must not be assumed universally available. IEEE extensions and proprietary facilities can also deviate from this classical model. [1], [3]

### 5.1. IDCODE Format

A conventional 32-bit identification register is laid out as follows: bits `31...28` identify the version, `27...12` the part number, `11...1` the manufacturer identity, and bit `0` is one. This is **not** a universal method of determining package variant, Flash capacity, or every die revision: the observed IDCODE must be interpreted using manufacturer documentation. The least significant bits are generally shifted out first. [11]

### 5.2. Capture Versus Update

During a scan, data may be shifted out over TDO while new data enters through TDI. Register capture does not necessarily mean an immediate change at external pins: the actual effect depends on the active instruction and the Update event. With EXTEST, new output-cell values can change connected board signals; a safe test program must therefore model nets, supplies, loads, and bidirectional lines.

## 6. Multiple Devices in One JTAG Chain

On boards with multiple devices, TCK and TMS are usually shared, while TDO of one device feeds TDI of the next. With correct wiring, the devices' instruction registers form one long logical scan chain. For N devices, the total IR scan length equals the sum of the individual instruction-register widths: `L_IR,total = sum(L_IR,i)`. The DR length depends on the instruction selected at each TAP: `L_DR,total = sum(L_DR,i)`. [4], [5]

[[FIG:chain|Figure 4. Three cascaded TAPs: shared TCK/TMS and serial propagation from TDI to TDO.]]

For example, with two neighboring devices in BYPASS and one device presenting a 32-bit IDCODE, the full DR scan is 34 bits long. The position of that 32-bit field, however, depends on the physical order of the devices. The TDI and TDO names on the programming cable do not automatically reveal the order of TAPs within a board or composite IC.

Finding a sequence of plausible IDCODEs does not always determine IR widths or the full chain topology. Debug tools therefore employ configured TAP definitions, BSDL information, and expected IDCODE values. Some SoCs include multiple internal TAPs, routing switches, or mechanisms for temporarily bypassing portions of the chain. [4], [5]

## 7. Boundary Scan as a PCB Fault-Detection Method

Boundary scan places dedicated test cells adjacent to digital I/O pins. An output cell can drive a controlled test value, while an input cell captures the observed level. Test software selects the relevant test mode, applies a sequence of electrically safe vectors, and compares captured bits with expected values. This can reveal certain open circuits, bridges between nets, wiring swaps, and assembly defects without contacting every trace with a probe. [1], [3]

Consider a simplified example: device A must drive logic one through a PCB trace to an input on device B. An open circuit, short, or conflicting driver may cause a different value to be captured at B. The method is not guaranteed to detect every defect: series resistors, isolated nets, analog components, power circuitry, pull resistors, parallel drivers, and pins without boundary cells all affect observability. Test coverage is determined by the netlist and electrical test model, not merely by the presence of a JTAG port.

### 7.1. Why EXTEST Is Not a "Safe Read"

Unlike SAMPLE/PRELOAD, EXTEST may actively drive levels specified by the test program onto IC pins. If another output driver remains active on a driven net, bus contention and excessive current can result. EXTEST must be enabled only after reviewing the schematic, signal directions, and BSDL. Boards containing power electronics or actuators need additional precautions to prevent unintended energization.

## 8. BSDL, SVF, and Related Tool Formats

BSDL (Boundary-Scan Description Language) is a machine-readable description of an IC's IEEE 1149.1 implementation. It specifies, as applicable, the IR width, instruction opcodes, boundary register, cell types, function pins, package mappings, and related properties. Its syntax is based on a restricted subset of VHDL. BSDL is not a full PCB schematic and does not guarantee that a particular physical device is functional. [3]

SVF (Serial Vector Format) represents sequences of TAP operations and test vectors. Its commands can define IR/DR scans, expected values, comparison masks, and wait intervals. It is useful to regard SVF as an executable specification of externally visible scan operations. But an SVF or a related compressed-vector file may include commands that change a target's configuration; running an unknown vector file is not a read-only diagnostic operation. [3], [5]

A reproducible test normally needs all of the following: the BSDL for each device, the board interconnect schematic, supply and voltage-level information, the adapter's electrical characteristics, TCK frequency, an operation log, and expected results. Missing any of these elements limits the strength of conclusions drawn from a detected fault.

## 9. JTAG as a Transport for Debugging and Programming

Many microcontrollers and processors expose on-chip debug functionality through JTAG: halting and resuming cores, single stepping, accessing registers and memory, and setting breakpoints. On FPGAs, JTAG is commonly used for configuration, chip identification, and communication with embedded logic analyzers. The specific mechanisms, however, are situated **behind** the TAP and are not defined by IEEE 1149.1 alone. Whether a feature is supported depends on the target IC, security state, adapter firmware, and host software. [5], [12]

The layered path can be expressed as `debugger -> adapter API -> TCK/TMS/TDI/TDO -> TAP/DR -> vendor debug access port -> memory or CPU`. JTAG standardizes substantial parts of the physical and scan-access layers, but does not standardize every processor family's debug registers.

### 9.1. JTAG, SWD, ISP, and CMSIS-DAP Are Different Concepts

| Term | What it denotes | Consequence |
|---|---|---|
| JTAG / IEEE 1149.1 | TAP and serial test-access architecture. | A scan chain may include multiple TAPs; features depend on each IC. |
| SWD | Two-signal hardware debug port in the Arm CoreSight ecosystem. | Not the four-signal IEEE 1149.1 JTAG interface. |
| ISP | In-system programming, sometimes via SPI or another interface. | Not a universal JTAG electrical specification. |
| CMSIS-DAP | Host-to-debug-adapter protocol and associated adapter firmware. | May expose JTAG and/or SWD; actual support must be queried or verified. |
| USB-UART | Conversion between USB and asynchronous UART. | Does not itself establish JTAG or SWD support. |

For Arm CoreSight, standard debug access can use either a physical JTAG port or SWD; CMSIS-DAP standardizes the host-to-adapter side. Thus the label "CMSIS-DAP" on a device does not prove that its firmware supports JTAG, just as a virtual COM port does not prove that its debug interface is operating. [12], [13]

## 10. JTAG Usage by Major FPGA, Microcontroller, and SoC Vendors

The same four-signal TAP can transport operations for very different internal mechanisms. On FPGAs, it is used to configure logic and exchange data with on-chip instrumentation; on microcontrollers, to communicate with a hardware debug subsystem; and on heterogeneous SoCs, to reach several independent access domains for the processor, programmable logic, and peripherals. The name of a USB cable or debugger cannot establish which functions are available without identifying the target device. [14]-[26]

[[FIG:ecosystems|Figure 5. Typical JTAG applications: FPGA configuration, MCU debugging, and access to multiple SoC domains. Functional rather than electrical diagram.]]

### 10.1. FPGAs: Configuration, On-Chip Instrumentation, and Service Operations

In modern FPGAs, JTAG often connects desktop tools to configuration controllers, identification registers, and embedded debug IP. JTAG itself is not a bitstream file format: configuration data are processed by an implementation-specific controller inside the FPGA or associated nonvolatile memory. For an SRAM-based FPGA, writing the active SRAM configuration and programming an external SPI Flash are different operations with different persistence. A *Program Device* action should not automatically be interpreted as reprogramming nonvolatile storage. [14]-[20]

| Vendor / ecosystem | Toolchain and components | JTAG use and important boundary |
|---|---|---|
| **AMD / Xilinx** | Vivado Hardware Manager, `hw_server`, ILA, VIO, JTAG-to-AXI. | Detects devices in the JTAG chain, configures FPGA/adaptive SoC devices, operates embedded ILA/VIO, and reaches AXI through a separate debug IP block. Not every operation involves or changes external Flash. [14] |
| **Altera / Intel FPGA** | Quartus Prime Programmer, JTAG Server, Signal Tap, Virtual JTAG, System Console. | Configuration and debugging over JTAG; Signal Tap buffers samples in on-chip memory and later transfers them over JTAG. Virtual JTAG enables user-defined access paths to RTL. [15], [16] |
| **Lattice** | Radiant / Diamond, Programmer, Reveal Inserter and Reveal Analyzer. | Programs supported devices and communicates with embedded analyzers and control logic. JTAG modes and configuration formats are device- and tool-version-dependent. [17] |
| **Gowin** | Gowin Programmer; Gowin Analyzer Oscilloscope (GAO). | Device discovery and configuration on supported families, including SRAM and nonvolatile modes where implemented. GAO signal extraction and JTAG support must be checked for the specific FPGA family. [18] |
| **Microchip FPGA** | Libero SoC, FlashPro Express, SmartDebug. | Supported PolarFire, PolarFire SoC, and related families provide JTAG-based programming and device-specific diagnostics of fabric, memory, and other resources. [19], [20] |

**AMD/Xilinx.** The software path separates the physical adapter, `hw_server`, Hardware Manager, and the `hw_device` object. Debugging user RTL requires ILA/VIO or JTAG-to-AXI Master IP to be included in the design. JTAG-to-AXI can initiate transactions to AXI-connected targets, but it does not turn JTAG itself into a standardized AXI bus: the conversion is performed by additional IP. For configurable devices, loading `.bit` or `.pdi` must also be distinguished from programming the configuration-memory IC. [14]

**Altera / Intel FPGA.** Quartus Prime can use JTAG for Signal Tap Logic Analyzer, virtual sources and probes, and user debug registers. Internal waveforms are sampled in the design's clock domain and stored in FPGA buffers; the stored samples are transferred over JTAG separately. Therefore TCK frequency does not determine the internal analyzer's sampling rate. With multidevice scan chains, correct JTAG Server configuration and device ordering are important. [15], [16]

**Lattice and Gowin.** Their development suites likewise distinguish generation of a configuration file, loading the FPGA, operations involving external or on-chip memory, and use of an embedded analyzer. The available features, pin assignments, and persistent-configuration modes can differ by device family. Technical documentation should identify the FPGA family, configuration image, programming mode, and instrument interface rather than using the term "JTAG" alone. [17], [18]

**Microchip FPGA.** FlashPro Express provides JTAG as one route for in-system programming; SmartDebug uses device-specific diagnostic resources accessible over JTAG to investigate fabric, memory, and certain high-speed blocks. This is more capable than classical boundary scan but is not part of the mandatory IEEE 1149.1 instruction set. [19], [20]

### 10.2. Microcontrollers: Hardware Debugging and Interface Selection

For microcontrollers, JTAG is often a physical route to the CPU core's debug module. Halting, stepping, breakpoints, and register access are defined by that module's architecture and the host debugger's support. Merely using an Arm, AVR, or RISC-V core does **not** guarantee that JTAG is available on external pins: a manufacturer may provide SWD, UPDI, debugWIRE, ICSP, or another interface instead. [12], [21]-[24]

| Vendor / family | Typical software and probes | Functional distinction |
|---|---|---|
| **ST STM32** | ST-LINK and STM32CubeProgrammer; JTAG or SWD on supported models. | Memory operations and debug control use the on-chip access subsystem. JTAG pin availability is device-specific; a UART/USB DFU bootloader is a separate access route. [21] |
| **NXP Arm MCUs** | MCUXpresso, LPC-Link/LPC-Link2, MCU-Link, J-Link. | Supported targets may use JTAG or SWD. CMSIS-DAP is the host-adapter interface and does not require both physical target ports. [22] |
| **Microchip AVR** | MPLAB / Atmel-ICE and generation-specific tools. | Some megaAVR/XMEGA devices offer JTAG; others use debugWIRE, UPDI, PDI, or SPI-ISP. Select the interface by the actual data sheet, not merely by the name AVR. [23] |
| **Espressif ESP32** | ESP-IDF, OpenOCD, and GDB. | Classic ESP32 devices use JTAG for hardware debug of Xtensa cores; UART/USB programming is a separate route. Port availability and pin mapping differ among newer families. [24] |

For Arm Cortex-M systems, SWD is frequently preferred because it conserves pins while serving comparable debugging purposes. When CoreSight JTAG-DP is implemented, TAP scanning reaches the debug port; further transactions with system components follow the Arm debug-access architecture. An SWJ-DP implementation may support both JTAG and SWD, but this is a property of the specific product, not a promise implied by a CMSIS-DAP label. [12], [13], [21]

AVR families have historically used several different interfaces: JTAG on selected megaAVR/XMEGA parts, debugWIRE on a range of smaller parts, UPDI on newer families, and SPI-ISP for programming certain classic AVR chips. A JTAG debugger cannot be attached to a device exposing only ISP merely because both devices are called "programmers." [23]

### 10.3. SoCs: Multiple Access Domains Behind One Connector

A complex SoC integrates processors, system interconnects, accelerators, peripheral controllers, and sometimes FPGA fabric. Its JTAG connection need not be a single TAP belonging to one CPU: it may be a compound chain, a switchable topology, or an entrance to a dedicated Debug Access Port (DAP). Documentation must distinguish CPU debug access, programmable logic, configuration control, and embedded instrumentation. [25]-[27]

**Arm + FPGA example: Zynq.** Zynq-7000 documents cascaded and independent JTAG topologies for the processing system (PS) and programmable logic (PL). A cascaded topology can make both domains reachable through one connector; independent operation uses different routes. Availability can vary with boot phase and security settings. Identifying PL does not automatically establish access to CPU debugging. [25]

**RISC-V SoC example.** The RISC-V external debug specification distinguishes the JTAG Debug Transport Module (DTM), Debug Module Interface (DMI), and Debug Module (DM). JTAG carries commands and data to the DTM; DMI accesses DM registers; and DM controls processor execution contexts (harts), breakpoints, and system-memory access to the extent implemented. The RISC-V Debug Specification describes this internal architecture, but does not require every RISC-V chip to expose a conventional JTAG connector. [26]

**FPGA SoC example: PolarFire SoC.** Its programmable fabric and RISC-V processing subsystem share a platform, but configuration programming and software debugging are served by different toolchains (Libero/FlashPro and SoftConsole). Whether physical access routes are shared on a particular board must be confirmed from that board's schematic and the device-family documentation. [19], [20], [27]

### 10.4. Comparison of Tasks and Permissible Technical Conclusions

| Task | What the JTAG path provides | What is required beyond IEEE 1149.1 |
|---|---|---|
| Device identification | IDCODE/BYPASS scans and TAP ordering. | Chain topology and manufacturer identification data. |
| PCB boundary scan | Control and observation of supported boundary cells. | BSDL, PCB net model, electrical safety checks, test vectors. |
| Configuration loading | A transport path for configuration data. | On-chip controller, proprietary instructions, correct image, SRAM/Flash mode. |
| Internal logic debugging | Communication with ILA, Signal Tap, Reveal, or SmartDebug. | Embedded debug IP and matching development tools. |
| CPU debugging | Access to debug modules and processor state. | CoreSight, RISC-V Debug, or a proprietary subsystem; access permissions. |
| MCU/SoC Flash programming | Possible transport for writing and verifying memory. | Device-specific Flash algorithm, loader, and security state. |

**Consequence of the comparison.** JTAG standardizes the entry architecture of test access, but is only the first layer in the stack `adapter -> TAP -> debug/configuration module -> memory or logic`. Practical reports should separately record the actual IC model, physical interface, host-tool version, internal mechanism used, and operation status (detection, readback, debug, configuration, or nonvolatile-memory programming). Conflating these layers yields false claims about compatibility and functionality. [14]-[27]

## 11. Physical Implementation and PCB Design

Standard signal names do not imply a single connector geometry: 10-, 14-, 20-pin, and proprietary connectors are encountered. Key orientation, pin-1 position, power direction, and the presence of VTref, TRST, and SRST depend on the target schematic. Without these checks, an adapter with the "right" number of contacts may still be electrically incompatible.

Key design concerns include matching logic levels, low-impedance ground return, ribbon-cable length, TCK edge rates, reflections, crosstalk, TDO delay, pull-up or pull-down requirements, and multiplexed-pin conflicts. When scans fail, lowering TCK and measuring waveforms with an oscilloscope are often useful first steps, but they do not replace checks of connector pinout and supply wiring. [4], [6]

Three reset actions must be distinguished: (a) a logical transition to Test-Logic-Reset through TMS/TCK; (b) physical TRST*, if fitted; and (c) system-level SRST, which may reset the processor and peripherals. These mechanisms are not interchangeable and can interact in board-specific ways. [6]

## 12. Extensions: Compact JTAG, High-Speed Access, and IJTAG

The IEEE standard family extends beyond the original 1149.1 architecture. Later work addresses more complex topologies, fewer physical connections, high-speed networks, and access to instrumentation embedded within a chip.

| Document | Scope | IEEE status on December 4, 2026 |
|---|---|---|
| IEEE 1149.1-2013 | Basic TAP and boundary-scan architecture. | Inactive-Reserved since March 21, 2024; P1149.1 in progress. |
| IEEE 1149.7-2022 | Reduced-pin/enhanced TAP, classes T0-T5, including two-wire operation. | Active Standard. |
| IEEE 1149.6-2015 | Boundary-scan testing of differential and AC-coupled links. | Inactive-Reserved since March 26, 2026; revision underway. |
| IEEE 1149.10-2017 | High-speed TAP, packet transport, on-chip data distribution. | Active Standard. |
| IEEE 1687-2014 | IJTAG: access to instrumentation embedded within an IC. | Inactive-Reserved since March 27, 2025; P1687 under development. |

IEEE 1149.7 is often called compact JTAG or cJTAG; its two-wire operation is not electrically interchangeable with Arm SWD. IEEE 1687 concerns accessing embedded instruments within complex ICs, rather than merely adding another external PCB connector. A document's IEEE lifecycle status does not automatically invalidate hardware implementing an older published edition. [1], [2], [7], [8], [9], [10]

## 13. Generic Initial JTAG Verification Procedure (No Memory Modification)

**Step 1 - document the system.** Identify the exact target device, supply voltage, JTAG circuit, adapter model and firmware, host software version, and connector pinout. Record the expected IDCODE and IR width where documented. Measurement conditions are part of the result.

**Step 2 - check the electrical interface.** With power removed, check for suspicious shorts and verify cable continuity. Then power the system and measure supply and reference voltages without issuing test-driving commands. Never connect an adapter's power output to an independently powered target without confirming the electrical design.

**Step 3 - reset the TAP state machine.** After power-up, apply TMS = 1 for at least five TCK cycles. When debugging at the signal level, confirm the physical waveforms with an oscilloscope. Entering Test-Logic-Reset is not an erase command, a CPU halt command, or a repair action for an invalid configuration.

**Step 4 - identify the chain.** Execute supported IDCODE/BYPASS reads and compare bit lengths and values with device documentation. Absence of an IDCODE is not proof that a TAP is absent. If results differ, reduce TCK and investigate pin mapping, mux settings, VTref, and chain order.

**Step 5 - preserve evidence.** Record TCK, device IDs, chain composition, TMS/TDI/TDO traces, software version, result of each check, and explicit PASS/FAIL criteria. Note separately that EXTEST, erase, configuration changes, and firmware programming **were not performed**.

| Verification | Evidence sufficient for the stated observation | What it does not establish |
|---|---|---|
| OS detects adapter | USB VID/PID and accessible device driver. | TCK/TMS electrical activity at the target. |
| TAP communication | Valid TAP transitions and repeatable DR/IR responses. | CPU-debug or memory-access capability. |
| IDCODE read | Value matches documentation and chain topology. | Absence of PCB interconnect defects. |
| Boundary scan | Test vectors demonstrably match captured pin states. | Complete coverage of all analog and digital defects. |
| CPU debugging | Controlled halt, state readback, and resume. | Compatibility with another chip sharing a CPU architecture. |

An illustrative OpenOCD configuration selects an interface file for the **actual adapter** and a target file for the **actual device**, then executes `init` and `scan_chain`. The paths below are placeholders; replace them with files present in your own OpenOCD installation:

```text
openocd -f interface/<adapter>.cfg -f target/<device>.cfg \
        -c "init; scan_chain; shutdown"
```

This command does not explicitly request Flash readback or programming, but any initialization actions inside user-selected configuration scripts must be examined separately. Detecting a TAP with OpenOCD does not guarantee automatic discovery of IR width: BSDL or the device data sheet is often required. [4], [5], [6]

## 14. Common Errors, Security, and Limits of Diagnosis

Common sources of incorrect interpretation include confusing JTAG with the adapter's USB interface, reversing connector orientation, omitting a common ground, incorrect VTref, excessive TCK frequency, wrong TAP order, assuming IDCODE is mandatory, and overlooking register Capture and Update actions. Multiplexed JTAG pins may be disabled by configuration or assigned another function.

The test port may offer extensive observation and control. Production devices often incorporate debug locks, configuration restrictions, and authentication policies. JTAG access is not a guaranteed bypass of memory protection; attempting to remove protection can erase user data or irreversibly modify device state. Verification should be performed only on equipment owned or explicitly authorized for testing, beginning with minimally invasive operations.

Finally, observation of a single TDO signal cannot reveal the entire internal implementation of an IC. A defensible conclusion must be tied to the instruction executed, the selected register chain, the TAP state, and an expected behavior model.

## 15. Conclusions

JTAG is best understood as a well-defined test-access infrastructure, not as the name of a particular USB programmer. Its technical core is the coordinated operation of four synchronous signals, a TAP finite-state machine, selectable IR/DR scan registers, and boundary-scan cells. This architecture enables interconnect testing and device discovery, and provides a foundation for more elaborate vendor-specific debug, programming, and configuration functions.

Sound engineering practice requires separating the standard itself, the board's electrical implementation, the particular chip's internal functions, and the capabilities of the test equipment. Successful identification is only a first tier of evidence: additional conclusions must be supported by reproducible measurements, relevant documentation, and a recorded test procedure.

## Bibliography and Standards References

[1] IEEE Standards Association. IEEE 1149.1-2013, *Test Access Port and Boundary-Scan Architecture*: standard page, revision history, and status. https://standards.ieee.org/ieee/1149.1/4484/

[2] IEEE Standards Association. P1149.1, *Standard for Test Access Port and Boundary-Scan Architecture*: active revision project. https://standards.ieee.org/ieee/1149.1/10977/

[3] Texas Instruments. *BSDL - Boundary-Scan Description Language*: purpose, format, and use. https://software-dl.ti.com/ccs/esd/documents/xdsdebugprobes/emu_bsdl.html

[4] OpenOCD. *TAP Declaration*: expected IDs, IR width, and discovery. https://openocd.org/doc/html/TAP-Declaration.html

[5] OpenOCD. *JTAG Commands*: IR/DR scanning and TAP states. https://openocd.org/doc/html/JTAG-Commands.html

[6] OpenOCD. *Reset Configuration*: differences between TRST and SRST. https://openocd.org/doc/html/Reset-Configuration.html

[7] IEEE Standards Association. IEEE 1149.7-2022, *Reduced-Pin and Enhanced-Functionality TAP*. https://standards.ieee.org/ieee/1149.7/7703/

[8] IEEE Standards Association. IEEE 1149.10-2017, *High-Speed Test Access Port and On-Chip Distribution Architecture*. https://standards.ieee.org/ieee/1149.10/5786/

[9] IEEE Standards Association. IEEE 1149.6-2015, *Boundary-Scan Testing of Advanced Digital Networks*: revision history and status. https://standards.ieee.org/ieee/1149.6/4706/

[10] IEEE Standards Association. IEEE 1687-2014, *Access and Control of Instrumentation Embedded within a Semiconductor Device*. https://standards.ieee.org/ieee/1687/3931/

[11] Arm. *ARM1020T Technical Reference Manual - IDCODE*: 32-bit identification register. https://support.arm.com/documentation/ddi0135/a/JTAG-Interface/IDCODE?lang=en

[12] Arm. *CMSIS-DAP Overview*: CoreSight, JTAG, and SWD access layers. https://arm-software.github.io/CMSIS_6/latest/DAP/index.html

[13] Arm. *CoreSight SoC-400 - JTAG and SWD Interface*: physical interface alternatives. https://support.arm.com/documentation/ddi0480/g/Debug-Access-Port/SWJ-DP/JTAG-and-SWD-interface

[14] AMD. *Vivado Design Suite User Guide: Programming and Debugging (UG908)*, 2026.2. Programming, `hw_server`, Hardware Manager, ILA, VIO, and JTAG-to-AXI. https://docs.amd.com/r/en-US/ug908-vivado-programming-debugging

[15] Altera. *Quartus Prime Pro Edition User Guide: Debug Tools - Debug via JTAG*, 26.1 (2026). JTAG Server, debug fabric, and Signal Tap. https://docs.altera.com/r/docs/683819/26.1/quartus-prime-pro-edition-user-guide-debug-tools/debug-via-jtag

[16] Altera. *Signal Tap Hardware and Software Requirements*, Quartus Prime 26.1 (2026). Internal sample buffering and readout over JTAG. https://docs.altera.com/r/docs/683819/26.1/quartus-prime-pro-edition-user-guide/signal-tap-hardware-and-software-requirements

[17] Lattice Semiconductor. *Radiant FPGA Design Software*: Programmer, Reveal Analyzer, and 2026.1 tool documentation. https://www.latticesemi.com/products/designsoftwareandip/fpgaandlds/radiant

[18] GOWIN Semiconductor. *Documentation Library*: Gowin Programmer User Guide (SUG502) and Gowin Analyzer Oscilloscope User Guide (SUG114), 2026 editions. https://gowinsemi.com/en/document/main/database/14/?order=DESC&page=1&support_search=&type=version

[19] Microchip. *FlashPro Express*: JTAG programming and ISP for Flash FPGAs. https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/programming-and-debug/flashpro-express

[20] Microchip. *SmartDebug*: FPGA diagnostics over JTAG in the Libero SoC ecosystem. https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/programming-and-debug/smartdebug

[21] STMicroelectronics. *STM32CubeProgrammer*: ST-LINK JTAG/SWD and bootloader interfaces. https://www.st.com/content/st_com/en/stm32cubeprogrammer.html

[22] NXP. *LPCXpresso Boards: Onboard Debuggers (LPC-Link/LPC-Link2)*, JTAG/SWD and CMSIS-DAP. https://www.nxp.com/design/design-center/development-boards-and-designs/lpcxpresso-boards%3ALPCXPRESSO-BOARDS

[23] Microchip. *AVR Device Interfaces*: JTAG, UPDI, debugWIRE, SPI-ISP, PDI, and TPI across AVR families. https://onlinedocs.microchip.com/oxy/GUID-1FB866E7-F8EE-4F6C-92ED-0F60E926A717-en-US-3/GUID-C07F9976-BE8E-4B71-9499-5DE823D12692.html

[24] Espressif Systems. *ESP-IDF Programming Guide - JTAG Debugging for ESP32*: OpenOCD, GDB, and hardware JTAG. https://docs.espressif.com/projects/esp-idf/en/latest/esp32/api-guides/jtag-debugging/

[25] AMD. *Zynq-7000 SoC Technical Reference Manual (UG585), JTAG and Debug Considerations*, v1.15 (2026). PS/PL domains, scan-chain topology, and security. https://docs.amd.com/r/en-US/ug585-zynq-7000-SoC-TRM/JTAG-and-Debug-Considerations

[26] RISC-V International. *RISC-V Debug Specification - System Overview*: DTM, DMI, DM, and hart. https://github.com/riscv/riscv-debug-spec/blob/main/overview.adoc

[27] Microchip Developer Help. *PolarFire SoC Applications - Microprocessor Subsystem and Libero SoC*: Libero, FlashPro Express, SmartDebug, and SoftConsole. https://developerhelp.microchip.com/xwiki/bin/view/software-tools/fpga-design-tools/polarfire-soc-apps-mss-libero/