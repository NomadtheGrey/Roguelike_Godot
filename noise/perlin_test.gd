extends Node3D
## Translation of PerlinTest.cs (Unity 4, RoguelikeTest).
##
## Fills a 512x512 texture with Perlin noise (greyscale) and displays
## it on a renderer. The original set the texture as the main texture
## of the GameObject's renderer material; here the same texture is the
## albedo of the quad MeshInstance3D child in main.tscn.
##
## Engine note: Unity's Mathf.PerlinNoise returns 0..1. Godot's
## FastNoiseLite in Perlin mode returns -1..1, so samples are remapped
## to 0..1 at the sample site. The pattern is the same kind of noise;
## the exact values differ between engines, which is expected in a
## translation and is not a repair made on the sly.

# Width and height of the texture in pixels.
@export var pix_width: int = 512
@export var pix_height: int = 512

# The origin of the sampled area in the plane.
@export var x_org: float = 0.0
@export var y_org: float = 0.0

# The number of cycles of the basic noise pattern that are repeated
# over the width and height of the texture.
# Named noise_scale because Node3D already owns `scale` (its transform).
@export var noise_scale: float = 1.0

var _noise := FastNoiseLite.new()
var _noise_image: Image
var _noise_texture: ImageTexture

@onready var _display: MeshInstance3D = $Display


func _ready() -> void:
	# Set up the texture and the noise source during processing.
	# FastNoiseLite defaults are not Perlin, so the type is named here.
	_noise.noise_type = FastNoiseLite.TYPE_PERLIN
	# Unity's PerlinNoise samples the coordinates it is given directly;
	# FastNoiseLite scales inputs by its frequency (0.01 by default),
	# so frequency 1.0 is what makes the same coordinates mean the same thing.
	_noise.frequency = 1.0
	_noise_image = Image.create(pix_width, pix_height, false, Image.FORMAT_RGB8)
	_noise_texture = ImageTexture.create_from_image(_noise_image)
	var material := StandardMaterial3D.new()
	material.albedo_texture = _noise_texture
	_display.material_override = material


func _calc_noise() -> void:
	# For each pixel in the texture...
	var y: int = 0
	while y < pix_height:
		var x: int = 0
		while x < pix_width:
			# Get a sample from the corresponding position in the noise
			# plane and create a greyscale pixel from it.
			var x_coord: float = x_org + float(x) / float(pix_width) * noise_scale
			var y_coord: float = y_org + float(y) / float(pix_height) * noise_scale
			var raw: float = _noise.get_noise_2d(x_coord, y_coord)
			var sample: float = clampf((raw + 1.0) * 0.5, 0.0, 1.0)
			_noise_image.set_pixel(x, y, Color(sample, sample, sample))
			x += 1
		y += 1
	# Copy the pixel data to the texture and load it into the GPU.
	_noise_texture.update(_noise_image)


func _process(_delta: float) -> void:
	# The original recalculated in Update, every frame; so does this.
	_calc_noise()
