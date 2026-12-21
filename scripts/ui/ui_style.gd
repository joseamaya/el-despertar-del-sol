class_name UiStyle
extends Resource
## How the interface looks (F12 task 8, GDD §12): the tocapu band that dresses the
## dialogue box, the bars and the menus, and the colours of their panels. One shared
## resource, so every screen changes at once.

## The drawing repeated along a band. The developer picks one.
enum Motif {
	## Small squares in diagonal runs of three colours, as the belt of Cusi's unku.
	CHECKS,
	## A square inside a square, with a dot in the middle.
	NESTED,
	## Stairs that lock into each other.
	STEPS,
}

@export var motif: Motif = Motif.CHECKS

@export_group("Tocapu")
## The cloth under the drawing: the red of Cusi's unku.
@export var ground: Color = Color("9e1a14")
@export var bright: Color = Color("dba829")
@export var dark: Color = Color("1c1817")
@export var pale: Color = Color("c9b38a")
## Height of a band; each drawing is a square of this side.
@export_range(6.0, 48.0, 1.0, "suffix:px") var band_height: float = 16.0
## The dark line above and below the drawings.
@export_range(0.0, 6.0, 1.0, "suffix:px") var band_edge: float = 2.0

@export_group("Paneles")
@export var panel: Color = Color(0.08, 0.06, 0.05, 0.86)
## The thin frame of panels and bars: worked stone.
@export var frame: Color = Color("8c8478")
@export_range(0, 6, 1, "suffix:px") var frame_width: int = 2
## The plate behind the speaker's name.
@export var plate: Color = Color("330d0a")
@export var speaker: Color = Color("f2bf59")
@export_range(0, 48, 1, "suffix:px") var panel_margin: int = 18

@export_group("Botones")
@export var button: Color = Color(0.14, 0.105, 0.085, 0.92)
@export var button_hover: Color = Color(0.22, 0.16, 0.12, 0.95)
@export var button_pressed: Color = Color("5c110d")
