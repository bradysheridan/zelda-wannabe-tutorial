extends AudioStreamPlayer3D

@onready var player: CharacterBody3D = get_parent()

func play_footstep() -> void:
	if not player.is_on_floor():
		return
		
	# For each collision event
	for i in player.get_slide_collision_count():
		var collision := player.get_slide_collision(i)

		# If collision is with the floor and floor has
		# footstep sounds, set audio stream to foostep sounds
		if collision.get_normal() == player.get_floor_normal():
			var collider := collision.get_collider() 
			if collider is WorldSounds:
				stream = collider.footstep_sounds
				break
				
	play()
