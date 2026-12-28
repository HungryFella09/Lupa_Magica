class_name MathCheck 
extends Node2D

@export var current_level:int = Game.current_level
var expected_result:int = 0
# 1,2,3 si cu regulile de pe github
@onready var output:Label = $Output
@onready var answer_buttons:Array[Button] = [$Answer1, $Answer2, $Answer3]
func generate_operation():
	var res
	match current_level:
		1:
			res = generate_expression(2,-1,10,1,9)
		2:
			res = generate_expression(2,-1,30,10,25)
		3:
			res = generate_expression(3,-1,30,1,30)
		_:
			print("Inca nu avem nivelul "+str(current_level))
			return
	output.text = res[0]
	expected_result = res[1]
func num_to_list(nr:int):
	var result = []
	while nr > 0:
		var last = nr % 10
		result.append(last)
		nr = int(nr/10)
	return result
func validate_term(a:int,b:int,addition:bool)->bool:
	if not addition and a < b:
		return false
	var A_list = num_to_list(a)
	var B_list = num_to_list(b)
	var n = len(A_list)
	var m = len(B_list)
	if n!=m:
		var diff = n-m
		var zeros = []
		if diff > 0:
			zeros.resize(n)
			zeros.fill(0)
			B_list = zeros + B_list
		else:
			zeros.resize(m)
			zeros.fill(0)
			A_list = zeros + A_list
	for i in range(n-1,-1,-1):
		if addition:
			if A_list[i]+B_list[i] > 10:
				return false
		else:
			if A_list[i] < B_list[i]:
				return false
	return true
func generate_expression(
						operands:int,
						current_result:int=-1,
						max_result:int=30,
						min_value:int=1,
						max_value:int=29
):
	"""
	Genereaza o expresie pentru partea de calcul dintre nivele
	"""
	print("Pana acum,am insumat "+str(current_result))
	if operands == 0 or max_result==0:
		return ["",0]
	var addition:bool = randf() >= 0.5 #fifty fifty :)
	var sign:String = " + " if addition else " - "
	var first:int = 0
	if current_result != -1:
		first = current_result
	else:
		first = 1 + randi() % max_result if current_result == -1 else current_result
		while first >= max_result or first not in range(min_value,max_value):
			first = 1 + randi() % max_result # daca generam deja rezultatul maxim intra in loop infinit ca nu il lasam sa puna zerouri	
	var next: int = 10
	if addition:
		while next <= first:
			next += 10
	var second:int = 10000
	second = min_value + randi() % max_value
	if current_result == -1:
		current_result = first
	while not validate_term(current_result,second,addition):
		second = min_value + randi() % max_value
	if operands == 1:
		if current_result == -1:
			push_error("Cumva s-a generat o expresie cu un singur numar")
		return [sign+str(second),second if addition else -second]
	var result:int = first + second if addition else first - second
	var output:String = str(first)+sign+str(second)
	
	var computed = generate_expression(operands-2,result,max_result-result)
	
	var new_output = output + computed[0]
	var new_result = result + computed[1]
	return [new_output,new_result]
	
func generate_answers() -> Array[int]:
	"""
	Rezultatul corect + 2 rezultate gresite, diferite intre ele, in ordine aleatorie
	"""
	var answers:Array[int] = [expected_result]
	while answers.size() < answer_buttons.size():
		var wrong:int = expected_result + randi_range(-5, 5)
		if wrong >= 0 and not answers.has(wrong):
			answers.append(wrong)
	answers.shuffle()
	return answers

func setup_buttons() -> void:
	var answers := generate_answers()
	for i in answer_buttons.size():
		var button := answer_buttons[i]
		button.text = str(answers[i])
		button.pressed.connect(_on_answer_pressed.bind(button, answers[i]))

func _on_answer_pressed(button:Button, answer:int) -> void:
	if answer == expected_result:
		Game.on_math_finished()
	else:
		button.disabled = true # nu poate gresi de doua ori cu acelasi raspuns
		Game.register_mistake()

func _on_ready() -> void:
	generate_operation()
	setup_buttons()
