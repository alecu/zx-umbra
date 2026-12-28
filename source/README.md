# Umbra – source code

Z80 assembly for the ZX Spectrum 128. Compile it with [sjasmplus](https://github.com/z00m128/sjasmplus):

```
cd source
sjasmplus main.asm
```

This makes `umbra.sna`, a 128K snapshot that starts the game in an emulator.

- `*.asm` – the program; `main.asm` includes everything else, `mem.asm` shows the memory map
- `data/` – ready-made tables the program needs: 3D models, graphics, music, stars and maths
