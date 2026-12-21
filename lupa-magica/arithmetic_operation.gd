class_name MathCheck 
extends Node2D

@export var current_level:int = Game.current_level
var expected_result:int = 0
# 1,2,3 si cu regulile de pe github
@onready var output:Label = $Output
@onready var answer_input:LineEdit = $AnswerInput
@onready var number_check= RegEx.create_from_string("[0-9]{1,}")
func generate_operation():
	var res
	match current_level:
		1:
			res = generate_expression(2,-1,10)
		2:
			res = generate_expression(2,-1,30)
		3:
			res = generate_expression(3,-1,30)
		_:
			print("Inca nu avem nivelul "+str(current_level))
			return
	output.text = res[0]
	expected_result = res[1]
func generate_expression(
						operands:int,
						current_result:int=-1,
						max_result:int=30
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
		while first >= max_result:
			first = 1 + randi() % max_result # daca generam deja rezultatul maxim intra in loop infinit ca nu il lasam sa puna zerouri
	
	var next: int = 10
	if addition:
		while next <= first:
			next += 10
	var max_second: int = (next - first) if addition else abs(next - 10 - first)
	if max_second <= 0:
		addition = not addition
		sign = " + " if addition else " - "
		max_second = (next - first) if addition else max(1, abs(next - 10 - first))
	var second: int = 1 + randi() % max_second
	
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
	
func check_result() -> bool:
	var entered = answer_input.text
	if entered.is_empty() or number_check.search(entered) == null:
		print("Utilizatorul nu a introdus un numar")
		return false
	var numeric:int = int(entered)
	if numeric != expected_result:
		print("Utilziatorul a introdus %d,diferit de rezultatul asteptat: %d" % [numeric,expected_result])
	return numeric == expected_result
	
func _on_button_pressed() -> void:
	if check_result():
		Game.on_math_finished()
	else:
		Game.register_mistake()

func _on_ready() -> void:
	generate_operation()
