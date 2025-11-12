extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var last_selected = null

@export var MOUSE_SENSITIVITY = 0.01
@onready var camera = $Camera3D
@onready var camera_rotator = $CameraRotator
@onready var ray_cast = $Camera3D/RayCast3D
@onready var pickup_joint = $Camera3D/PickupJoint

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) 

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		self.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		
		camera_rotator.rotate.x(-event.relative.y * MOUSE_SENSITIVITY)
		camera.rotation.x = clamp(camera_rotator.x, -0.9, 0.9)
		camera_rotator.rotation = camera.rotation

func _process(delta: float) -> void:
	var selected
	if ray_cast.is_colliding():
		selected = ray_cast.get_collider()
		if selected.is_in_group("pickable"):
			selected.ray_select()
			
			if Input.is_action_just_pressed("interact"):
				pickup_joint.node_b = selected.get_path()
	
	if Input.is_action_just_released("interact"):
		pickup_joint.set_node_b("")
	
	if last_selected:	
		if last_selected != selected and last_selected.is_in_group("pickabel"):
			last_selected.ray_deselect()
			
	last_selected = selected

func _physics_process(delta: float) -> void:
	
	var player_dir = Input.get_vector("left", "right", "down", "up")
	
	#self.velocity.x = player_dir.x * SPEED
	#self.velocity.z = player_dir.z * SPEED
	
	self.velocity = ((-self.transform.basis.z * player_dir.y) + (self.transform.basis.x * player_dir.x)) * SPEED
	self.velocity.y = 0
	
	move_and_slide()
