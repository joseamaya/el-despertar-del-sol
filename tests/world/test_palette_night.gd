extends GdUnitTestSuite
## The night palettes (F11 task 2): dark sky, the moon as the "sun", glow on and a dark
## far backdrop; the day palettes stay as they were (no glow, full sky and backdrop).

const NIGHT: Array[String] = [
	"res://resources/style/palette_noche_clara.tres",
	"res://resources/style/palette_noche_cerrada.tres",
	"res://resources/style/palette_noche_plateada.tres",
]
## Carmenca's amanecer_calido left this list in F12 task 7: it has glow and a smaller sun
## halo on purpose (test_palette_materials checks it).
const DAY: Array[String] = [
	"res://resources/style/palette_altura_fria.tres",
	"res://resources/style/palette_amanecer_suave.tres",
	"res://resources/style/palette_contraste.tres",
]


func test_night_palettes_are_dark_and_glow() -> void:
	for path: String in NIGHT:
		var p := load(path) as PaletteTuning
		assert_object(p).override_failure_message(path).is_not_null()
		assert_bool(p.glow_enabled).override_failure_message(path).is_true()
		assert_float(p.sky_energy).override_failure_message(path).is_less(1.0)
		assert_float(p.far_light).override_failure_message(path).is_less(0.5)
		assert_float(p.sun_energy).override_failure_message(path).is_less(0.5)
		assert_float(p.sky_top.get_luminance()).override_failure_message(path).is_less(0.15)


func test_the_night_environment_has_glow_and_a_dim_sky() -> void:
	var p := load(NIGHT[0]) as PaletteTuning
	var env: Environment = PaletteMaterials.environment_for(p)
	assert_bool(env.glow_enabled).is_true()
	var sky := env.sky.sky_material as ProceduralSkyMaterial
	assert_float(sky.energy_multiplier).is_equal_approx(p.sky_energy, 0.001)
	assert_float(sky.sun_angle_max).is_equal_approx(p.sun_halo_deg, 0.001)


func test_day_palettes_are_unchanged() -> void:
	for path: String in DAY:
		var p := load(path) as PaletteTuning
		assert_bool(p.glow_enabled).override_failure_message(path).is_false()
		assert_float(p.sky_energy).is_equal(1.0)
		assert_float(p.far_light).is_equal(1.0)
		assert_float(p.sun_halo_deg).is_equal(30.0)
