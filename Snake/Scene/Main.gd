extends Node
@export var snake_scene : PackedScene

# Game Variables
var score : int
var game_started : bool = false

# Grid Variables
var cells : int = 20
var cell_size : int = 50 

# Food Variables
var food_pos : Vector2
var regen_food : bool = true

# Snake Variables
var old_data : Array
var snake_data : Array
var snake : Array

# Rock Variables
var rock_pos : Vector2
var gen_rock : bool = true
var num_of_rocks : Dictionary

# Movement Variables
var start_pos = Vector2(9, 9)
var up = Vector2(0, -1)
var down = Vector2(0, 1)
var left = Vector2(-1, 0)
var right = Vector2(1, 0)
var move_direction : Vector2
var can_move : bool


# Called when the node enters the scene tree for the first time.
func _ready():
	new_game()

# Starts the game at the beginning. Can be used to restart.
func new_game():
	get_tree().paused = false
	get_tree().call_group("segments", "queue_free")
	$GameOverMenu.hide()
	score = 0;
	$Hud.get_node("ScoreLabel").text = "Score = " + str(score)
	move_direction = up
	can_move = true
	generate_snake()
	move_food()
	
func generate_snake():
	old_data.clear()
	snake_data.clear()
	snake.clear()
	
	for i in range(3):
		add_segment(start_pos + Vector2(0, i))
	
func add_segment(pos):
	snake_data.append(pos)
	var SnakeSegment = snake_scene.instantiate()
	SnakeSegment.position = (pos * cell_size) + Vector2(0, cell_size)
	add_child(SnakeSegment)
	snake.append(SnakeSegment)
	
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	move_snake()
	
func move_snake():
	if can_move:
		# Updates moves from key presses. These 4 if statements will keep the snake from moving inward on itself.
		if Input.is_action_just_pressed("move_down") and move_direction != up:
			move_direction = down
			can_move = false
			if not game_started:
				start_game()
				
		if Input.is_action_just_pressed("move_up") and move_direction != down:
			move_direction = up
			can_move = false
			if not game_started:
				start_game()
				
		if Input.is_action_just_pressed("move_left") and move_direction != right:
			move_direction = left
			can_move = false
			if not game_started:
				start_game()
				
		if Input.is_action_just_pressed("move_right") and move_direction != left:
			move_direction = right
			can_move = false
			if not game_started:
				start_game()
				
func start_game():
	game_started = true
	$MoveTimer.start()


func _on_move_timer_timeout():
	# Allows the snake to move.
	can_move = true
	# Use the snakes previous position to move the segments.
	old_data = [] + snake_data
	snake_data[0] += move_direction
	for i in range(len(snake_data)):
		# Move all the segments of the snake along by one.
		if i > 0:
			snake_data[i] = old_data[i - 1]
		snake[i].position = (snake_data[i] * cell_size) + Vector2(0, cell_size)
	check_out_of_bounds()
	check_self_eaten()
	check_food_eaten()
	check_rock_hit()
	
func check_out_of_bounds():
	if snake_data[0].x < 0 or snake_data[0].x > cells - 1 or snake_data[0].y < 0 or snake_data[0].y > cells - 1:
		end_game()
		
func check_self_eaten():
	for i in range(1, len(snake_data)):
		if snake_data[0] == snake_data[i]:
			end_game()
			
func check_food_eaten():
	if snake_data[0] == food_pos:
		score += 1
		$Hud.get_node("ScoreLabel").text = "Score = " + str(score)
		add_segment(old_data[-1])
		move_food()
#		spawn_rock(food_pos)
		
		
func move_food():
	while regen_food:
		regen_food = false
		food_pos = Vector2(randi_range(0, cells - 1), randi_range(0, cells - 1))
		for i in snake_data:
			if food_pos == i:
				regen_food = true
	$Food.position = (food_pos * cell_size)+ Vector2(0, cell_size)
	regen_food = true
	spawn_rock(food_pos)

	
func spawn_rock(food_pos):
	while gen_rock:
		gen_rock = false
		rock_pos = Vector2(randi_range(0, cells - 1), randi_range(0, cells - 1))
		if rock_pos == food_pos:
			gen_rock = false
		for i in snake_data:
			if rock_pos == i:
				gen_rock = false
	$Rock.position = (rock_pos * cell_size)+ Vector2(0, cell_size)
	$Rock.position = (rock_pos * cell_size)+ Vector2(0, cell_size)
	gen_rock = true

func check_rock_hit():
	if rock_pos == snake_data[0]:
		end_game()

func end_game():
	$GameOverMenu.show()
	$MoveTimer.stop()
	game_started = false
	get_tree().paused = true

func _on_game_over_menu_restart():
	new_game()
