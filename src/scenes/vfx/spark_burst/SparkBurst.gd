extends CPUParticles2D
class_name SparkBurst

func _ready() -> void:
	one_shot = true
	finished.connect(queue_free)

## Fire one-shot colored burst and auto delete when finished
func burst(spark_color: Color, particle_count: int = 16) -> void:
	amount = particle_count
	color = spark_color
	emitting = true
