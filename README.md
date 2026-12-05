# MPEG-Style Video Compression (MATLAB)

![MATLAB](https://img.shields.io/badge/MATLAB-R2021b%2B-0076A8)
![License](https://img.shields.io/badge/license-MIT-green)

A simplified H.264 / MPEG video codec written from scratch in MATLAB. One **reference frame** per second is compressed with our own JPEG encoder. The frames in between are predicted from it with **block motion compensation**, and only the motion vectors and the prediction error are compressed.

## How it works

```mermaid
flowchart LR
    A[Video frame<br/>grayscale] --> B{First frame<br/>of the second?}
    B -- yes --> C[JPEG<br/>DCT, quantise, zigzag,<br/>run length, Huffman]
    B -- no --> D[8x8 block matching<br/>against the reference]
    D --> E[Motion vectors +<br/>prediction error]
    E --> C
    C --> F[Decoder rebuilds<br/>the frame]
    F --> G[Output video]
```

1. **JPEG** (`JPEG.m`): split the image into 8×8 blocks, apply the DCT, divide by a quantisation table, read the coefficients in zigzag order, run-length encode the zeros, then Huffman-code the result. Two tables are provided: `Q = 1` keeps more detail, `Q = 2` compresses more.
2. **Motion search** (`searchRegion.m`, `MatchingBlocks.m`): for every 8×8 block of the current frame, search the area around the same position in the reference frame and keep the offset with the smallest error.
3. **Reconstruction** (`RefBlock.m`): the decoder takes the reference block that the motion vector points to and adds the decoded prediction error.

## Results (original version)

Measured on a 4-second clip, before the fixes listed below:

| Quantisation table | Compression ratio | Run time |
|---|---|---|
| Low (`Q = 1`) | 11.0 | about 15 min |
| High (`Q = 2`) | 20.8 | about 10 min |

In a viewing test, the low-quantisation video looked almost identical to the original (mean score 5 of 5) and the high-quantisation one scored about 4.6 of 5.

## Running it

1. Put a video named `movingKid.mp4` in `src/` (or change the file name at the top of `Main.m`).
2. In MATLAB, open the `src/` folder and run `Main.m`. It writes the decoded video to `yourvideoQ2.mp4` and prints the compression ratio.

`DCT.m` compresses a single image (`cameraman.tif`, included with MATLAB) to show the JPEG steps, and `STEPS.m` walks through encoding and decoding two frames with figures.

Requires the Image Processing Toolbox.

## Fixes in this version

The plain `.m` files in `src/` contain these fixes. They have not been re-run yet because MATLAB was not available, so the results above are from the original code.

- **Reference frames:** the test that decides when to send a new reference frame was inverted, so almost every frame was sent as a full JPEG and motion compensation was only used once per second. A reference frame is now sent at frames 1, fps + 1, 2·fps + 1, and so on.
- **Motion vectors:** the decoder used the motion vector of block (1, 1) for every block. Each block now uses its own.

**Known limitation:** the prediction error and the motion vectors are converted to `uint8` before JPEG coding, which turns negative values into 0. Fixing this needs an offset or a signed coder.

## Project structure

```text
src/             plain MATLAB code (run from here)
  Main.m           full codec: encode, decode and write the video
  JPEG.m           JPEG encoder and decoder
  searchRegion.m   search window for a block
  MatchingBlocks.m best match and prediction error for a block
  RefBlock.m       reference block from a motion vector (decoder)
  get_frame.m      read one frame as grayscale
  DCT.m, STEPS.m, video_to_grey.m   demos and helpers
live_scripts/    the original MATLAB live scripts (.mlx) with their figures
```

## Team

Youssef Mahmoud Mohamed, Hossam Ashraf Fathy and Mohamed Helmy ElMalkh. Released under the [MIT license](LICENSE).
