import java.util.Optional;

class StrokeSettings
{
  color stroke_color = 255;
  float stroke_weight = .1;
}

final StrokeSettings DEFAULT_STROKE = new StrokeSettings();

class GradientSettings
{
  color initial_color = #222222;
  color final_color = #666666;
  
  GradientSettings()
  {
  }
  
  GradientSettings(color initial_color, color final_color)
  {
    this.initial_color = initial_color;
    this.final_color = final_color;
  }
}

final GradientSettings DEFAULT_GRADIENT = new GradientSettings();
final GradientSettings GRADIENT_TEAL_LOVE = new GradientSettings(#11ffbd, #aaffa9);
final GradientSettings GRADIENT_EMO_KID = new GradientSettings(#556270, #ff6b6b);
final GradientSettings GRADIENT_SHORE = new GradientSettings(#70e1f5, #ffd194);
final GradientSettings GRADIENT_MOONLIT_ASTEROID = new GradientSettings(#0f2027, #2c5364);
final GradientSettings GRADIENT_JUPITER = new GradientSettings(#19547b, #ffd89b);

class RotatedSquareSettings
{
  float min_square_size = 20;
  float angle_increment = PI/7;

  // display settings
  GradientSettings gradient = DEFAULT_GRADIENT;
  Optional<StrokeSettings> stroke = Optional.of(DEFAULT_STROKE);
};

final RotatedSquareSettings DEFAULT_SETTINGS = new RotatedSquareSettings();

void setup()
{
  size(3440, 1440);
  
  var settings = DEFAULT_SETTINGS;
  float current_size = min(width, height);

  translate(width/2, height/2);;
  if (settings.stroke.isPresent())
  {
    strokeWeight(settings.stroke.get().stroke_weight);
    stroke(settings.stroke.get().stroke_color);
  }
  else
  {
    noStroke();
  }
  fill(settings.gradient.initial_color);
  rect(-width/2, -height/2, width, height);

  // 1. We first think about constructing the spiral from the smallest out to the largest:
  //    after each rotation, we grow our square by cos + sin - taken directly from right triangles.
  //    So if instead of growing we want to shrink from largest to smallest, we should divide after each rotation
  //
  // 2. Because we're lerping between two colors, we want a definitive start and end,
  //    so really we need to find the number of iterations we take.
  //    We divide by sin + cos each step, and stop when our side length is less than min.
  //    This gives us the formula: width/(sin + cos)^n <= min_width
  //
  // 3. Solving for n gives us the formula below
  float theta = settings.angle_increment;
  int N = ceil(log(width/settings.min_square_size)/log(cos(theta) + sin(theta)));

  for (int i = 1; i < N; i += 1)
  {
    fill(lerpColor(settings.gradient.initial_color, settings.gradient.final_color, i/float(N)));
    current_size = next_square(settings.angle_increment, current_size);
  }
  
  String image_name = "rotated-squares-%dx%d.png";
  save(String.format(image_name, width, height));
}

float next_square(float theta, float side)
{
  rotate(-theta);
  side /= cos(theta) + sin(theta);
  rect(-side/2, -side/2, side, side);
  return side;
}
