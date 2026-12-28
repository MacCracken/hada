# 004 — An image's sides have to be multiples of 4, and at most 8192

**Affects**: everything that is written, and the limits for reading.

The KTX2 format and Vulkan allow blocks for an image of any size. WebGPU doesn't: the full image's width and height have to be multiples of the block's, which
is 4. mabda draws through it, and refuses such a file: "Width 13 is not a multiple of Bc7RgbaUnormSrgb's block width (4)" (2026-12-28, wgpu-native as mabda
4.5.4 pins it). The smaller levels may have any size.

mabda also takes no side above 8192, for compressing or for loading, though graphics cards take 16384.

Nothing in AGNOS could load such a file. So `hada_ktx2` refuses the first with an error of its own, and images are read up to 8192 texels a side.
