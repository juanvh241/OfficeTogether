shader_type canvas_item;
// Corte de luz: todo oscuro salvo un círculo alrededor de cada jugador.

uniform vec2 origin;
uniform vec2 lights[2];
uniform int light_count = 0;
uniform float radius = 130.0;
uniform float strength = 0.0;
uniform vec4 darkness : source_color = vec4(0.015, 0.02, 0.05, 0.97);

varying vec2 place;

void vertex() {
	place = VERTEX + origin;
}

void fragment() {
	float nearest = 100000.0;
	for (int i = 0; i < light_count; i++) {
		nearest = min(nearest, distance(place, lights[i]));
	}
	// Borde en dos escalones planos, como el resto del dibujo
	float shade = 0.5 * smoothstep(radius - 1.5, radius + 1.5, nearest);
	shade += 0.5 * smoothstep(radius * 1.22 - 1.5, radius * 1.22 + 1.5, nearest);
	COLOR = vec4(darkness.rgb, darkness.a * shade * strength);
}
