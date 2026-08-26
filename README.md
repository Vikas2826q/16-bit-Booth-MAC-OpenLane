# 16-bit Radix-4 Booth MAC � RTL to GDS using OpenLane

A 16-bit signed Multiply-Accumulate (MAC) unit designed in Verilog using a Radix-4 Booth multiplier and implemented through an RTL-to-GDS flow using OpenLane.

## Project Overview

This project implements a custom 16-bit MAC unit consisting of:

* 16-bit signed inputs `A` and `B`
* Radix-4 Booth encoding
* Partial-product generation
* Balanced partial-product adder tree
* 32-bit multiplication result
* 40-bit accumulator
* Synchronous clear (`clr`)
* Enable control (`en`)
* Asynchronous active-low reset (`rst_n`)

The design was taken from RTL through synthesis, floorplanning, placement, clock-tree synthesis, routing and final GDS generation.

## Architecture


             B[15:0]
                |
                v
       +------------------+
       | Booth Preprocess |
       +------------------+
                |
                v
       8 Radix-4 Groups
                |
                v
       +------------------+
       | Booth Encoders   |
       +------------------+
                |
                v
       +------------------+
 A --->| Partial Product  |
       | Generation / MUX |
       +------------------+
                |
                v
       8 Partial Products
                |
                v
       +------------------+
       | Balanced Adder   |
       |      Tree        |
       +------------------+
                |
                v
          32-bit Product
                |
                v
       +------------------+
       | Sign Extension   |
       +------------------+
                |
                v
       +------------------+
       | 40-bit Accumulator|
       +------------------+
                |
                v
        Accumulator[39:0]
```

## Radix-4 Booth Multiplier

The multiplier uses Radix-4 Booth encoding to reduce the number of partial products.

For a 16-bit multiplier:

frac(16)/(2)=8


Therefore, the design generates eight Booth groups and corresponding partial products.

The Booth encoder supports the operations:

| Booth Group | Operation |
| ----------- | --------- |
| 000         | 0         |
| 001         | +A        |
| 010         | +A        |
| 011         | +2A       |
| 100         | -2A       |
| 101         | -A        |
| 110         | -A        |
| 111         | 0         |

Two's-complement correction is applied for negative partial products.

## MAC Operation

The 32-bit multiplication result is sign-extended to 40 bits and accumulated:

$$
Accumulator_{next}
=
Accumulator + (A\times B)
$$

When `en = 0`, the accumulator retains its previous value.

When `clr = 1`, the accumulator is synchronously cleared.

When `rst_n = 0`, the accumulator is asynchronously reset to zero.

## RTL-to-GDS Flow

```text
Verilog RTL
    |
    v
RTL Simulation / Verification
    |
    v
Yosys Synthesis
    |
    v
Floorplanning
    |
    v
Placement
    |
    v
Clock Tree Synthesis
    |
    v
Global Routing
    |
    v
Detailed Routing
    |
    v
Physical Verification
    |
    +---- DRC
    +---- LVS
    +---- Antenna
    |
    v
Final GDSII
```

## Tools and Technologies

* Verilog HDL
* Yosys
* OpenLane
* OpenROAD
* Magic
* KLayout
* Netgen
* SKY130-based standard-cell flow
* IIC OSIC Tools

## Implementation Results

| Parameter             |                   Result |
| --------------------- | -----------------------: |
| Architecture          | 16-bit Radix-4 Booth MAC |
| Multiplier            |              16 × 16 bit |
| Product width         |                   32 bit |
| Accumulator width     |                   40 bit |
| Physical area         |              ~29,000 µm² |
| Physical area         |               ~0.029 mm² |
| Standard-cell area    |               ~5,500 µm² |
| Total power           |              ~0.01339 mW |
| Internal power        |              ~0.00601 mW |
| Switching power       |              ~0.00738 mW |
| Leakage power         |          ~2.19 × 10?8 mW |
| Hold WNS              |                     0 ns |
| Hold TNS              |                     0 ns |
| Worst setup WNS       |                -8.385 ns |
| Worst setup TNS       |              -132.994 ns |
| DRC                   |                     PASS |
| LVS                   |                     PASS |
| Antenna               |                     PASS |
| Power-grid violations |                        0 |

## Timing Analysis

Hold timing is clean for the analyzed corners:

* Hold WNS = 0 ns
* Hold TNS = 0 ns

The current implementation has setup timing violations at the SS 100°C, 1.60 V corner.

Worst observed setup values:

* WNS = -8.385 ns
* TNS = -132.994 ns

Therefore, further timing optimization would be required for complete timing closure.

## Physical Verification

The final routed design passed the major physical verification checks:

* **DRC:** PASS
* **LVS:** PASS
* **Antenna:** PASS
* **Power-grid violations:** 0

These checks confirm that the generated physical layout is free from the reported design-rule, layout-versus-netlist and antenna violations.

## Final GDS Layout

The final GDS generated by the OpenLane flow is available in:


layout/MAC_unit.gds

![Final GDS Layout](layout/MAC_unit_GDS.png)

The final physical dimensions are approximately:

```text
Width  � 165.2 µm
Height � 175.9 µm
Area   � 29,000 µm²
       � 0.029 mm²
```

## Project Structure

```text
16-bit-Booth-MAC-OpenLane/
¦
+-- rtl/
¦   +-- MAC_unit.v
¦
+-- verification/
¦   +-- tb_MAC_unit.v
¦
+-- openlane/
¦   +-- config.json
¦
+-- netlist/
¦   +-- MAC_unit_mapped.v
¦
+-- layout/
¦   +-- MAC_unit.gds
¦
+-- results/
¦   +-- MAC_unit.sdc
¦   +-- MAC_unit.nl.v
¦   +-- metrics.csv
¦   +-- metrics.json
¦   ¦
¦   +-- power/
¦   ¦   +-- irdrop.rpt
¦   ¦   +-- net-VPWR.csv
¦   ¦   +-- net-VGND.csv
¦   ¦
¦   +-- physical_verification/
¦       +-- drc_violations.magic.rpt
¦       +-- lvs.netgen.rpt
¦       +-- antenna_summary.rpt
¦
+-- docs/
    +-- MAC_unit_full module picture.yosys_show.png
```

## Key Learning Outcomes

Through this project, the following ASIC design concepts were implemented and analyzed:

* RTL design of arithmetic hardware
* Radix-4 Booth multiplication
* Partial-product generation
* Balanced adder-tree architecture
* MAC datapath design
* RTL synthesis
* Standard-cell implementation
* Floorplanning and placement
* Clock Tree Synthesis
* Global and detailed routing
* Timing analysis
* Power analysis
* DRC and LVS verification
* Antenna verification
* Final GDSII generation

## Future Improvements

Potential improvements include:

* Timing optimization to eliminate setup violations
* Optimization of maximum slew violations
* Further area optimization
* Power optimization
* Improved timing constraints and timing closure
* Comparison with alternative multiplier architectures

## Author

**Vikas Gowdas M S**

Master's Student � Electrical Engineering / Electronics Design and Technology

Interested in ASIC Design, RTL Design, VLSI
