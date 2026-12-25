class_name TilingNoise
extends RefCounted
## Soft noise that repeats without a seam, shared by the shaders of the clouds, the wind, the
## ground and the smoke: made once, the same in every run.

const SIZE: int = 512

static var _image: Image
static var _texture: ImageTexture


static func image() -> Image:
	if _image == null:
		var source := FastNoiseLite.new()
		source.seed = 1438
		source.frequency = 4.0 / SIZE
		source.fractal_octaves = 5
		_image = source.get_seamless_image(SIZE, SIZE)
		_image.generate_mipmaps()
	return _image


static func texture() -> ImageTexture:
	if _texture == null:
		_texture = ImageTexture.create_from_image(image())
	return _texture
