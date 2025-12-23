class_name PlayerController
extends CharacterBody3D

@export var debug: bool = false

@export_category("References")
@export var camera: CameraController
@export var state_chart: StateChart
@export var standing_collision: CollisionShape3D
@export var crouching_collision: CollisionShape3D
@export var crouch_check: ShapeCast3D
@export var interaction_raycast: RayCast3D

@export_category("Movement Settings")
@export_group("Easing")
@export var acceleration: float = 1.0
@export var deceleration: float = 1.0
@export_group("Speed")
@export var default_speed: float = 5.0
@export var sprint_speed_modifier: float = 1.5
@export var crouch_speed_modifier: float = 0.3

@export_category("Jump Settings")
@export var jump_velocity: float = 5.0

var input_dir: Vector2 = Vector2.ZERO
var movement_velocity: Vector3 = Vector3.ZERO
var sprint_modifier: float = 1.0 # check if we really need it
var crouch_modifier: float = 1.0 # check if we really need it
var speed: float = 0.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var speed_modifier = sprint_modifier * crouch_modifier
	speed = default_speed * speed_modifier
	
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var current_velocity = Vector2(movement_velocity.x, movement_velocity.z)
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		current_velocity = lerp(current_velocity, Vector2(direction.x, direction.z) * speed, acceleration)
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, deceleration)
	
	movement_velocity = Vector3(current_velocity.x, velocity.y, current_velocity.y)
	
	velocity = movement_velocity
	
	move_and_slide()

func update_rotation(rotation_input) -> void:
	global_transform.basis = Basis.from_euler(rotation_input)

func walk() -> void:
	sprint_modifier = 1.0

func sprint() -> void:
	sprint_modifier = sprint_speed_modifier

func stand() -> void:
	crouch_modifier = 1.0
	standing_collision.disabled = false
	crouching_collision.disabled = true

func crouch() -> void:
	crouch_modifier = crouch_speed_modifier
	standing_collision.disabled = true
	crouching_collision.disabled = false

func jump() -> void:
	velocity.y += jump_velocity
