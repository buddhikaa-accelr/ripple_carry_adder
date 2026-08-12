

## Run commands

Generate the registered waveform VCD:

```bash
cd /home/sky/Documents/prep/rca_project
make sim/dump.vcd
```

Generate the combinational waveform VCD:

```bash
cd /home/sky/Documents/prep/rca_project
make sim/dump_comb.vcd
```

Open the registered waveform in GTKWave:

```bash
env -u GTK_PATH -u GTK_EXE_PREFIX -u GTK_IM_MODULE_FILE -u GTK_MODULES -u XDG_DATA_DIRS -u XDG_CONFIG_DIRS PATH=$PATH gtkwave sim/dump.vcd
```

Open the combinational waveform in GTKWave:

```bash
env -u GTK_PATH -u GTK_EXE_PREFIX -u GTK_IM_MODULE_FILE -u GTK_MODULES -u XDG_DATA_DIRS -u XDG_CONFIG_DIRS PATH=$PATH gtkwave sim/dump_comb.vcd
```
