class_name Sorter
extends Resource

func sort(input: Array) -> Array[Vector2i]:
	var swaps: Array[Vector2i] = []

	for i in input.size():
		if input[i] is not DiceState:
			continue

		var lowest_index := i
		var lowest_face = input[i].rolled_face

		for j in range(i + 1, input.size()):
			if input[j] is not DiceState:
				continue

			if input[j].rolled_face < lowest_face:
				lowest_index = j
				lowest_face = input[j].rolled_face

		if lowest_index != i:
			swaps.append(Vector2i(i, lowest_index))

			# Simulate the swap so subsequent swaps are based on the current state.
			var temp = input[i]
			input[i] = input[lowest_index]
			input[lowest_index] = temp

	return swaps
