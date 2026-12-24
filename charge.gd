extends StaticBody2D
@onready var positive=$positive
@onready var negative=$negative

func initialize(charge):
	if charge==true:
		positive.show()
		negative.hide()
	else:
		positive.hide()
		negative.show()
