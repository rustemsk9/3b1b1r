# Manim (Mathematical Animation Engine) - 3Blue1Brown Style Visualizations

## Overview
Master 3Blue1Brown's mathematical animation library (manim) for creating stunning mathematical visualizations. Learn to animate complex concepts, integrate data with plots, and render partial scenes for efficient workflows.

**What is Manim?**
Manim is a mathematical animation engine used by 3Blue1Brown (Grant Sanderson) for his educational YouTube videos. It provides programmatic control over mathematical visualizations.

**Prerequisites:**
- Python 3.8+
- Strong understanding of mathematics
- Basic understanding of graphics concepts
- ffmpeg for video rendering

**Learning Outcomes:**
- Install and configure manim on macOS (x86_64 and ARM)
- Create mathematical animations programmatically
- Render partial scenes for efficiency
- Integrate plots and data visualizations
- Build complex scenes with transformations
- Export production-quality videos

---

## Exercise 0: Manim Installation and Setup

**Objective:** Install manim correctly for both x86_64 and ARM macOS architectures.

### Installation for x86_64 macOS (Intel Macs)

**Method 1: Using pip (Recommended)**
```bash
# Install dependencies via Homebrew
brew install py3cairo ffmpeg

# Create virtual environment
python3 -m venv manim_venv
source manim_venv/bin/activate

# Install manim community edition
pip install manim

# Verify installation
manim --version

# Test with example
manim -pql example_scene.py SquareToCircle
```

**Method 2: Using conda**
```bash
# Create conda environment
conda create -n manim python=3.11
conda activate manim

# Install manim
conda install -c conda-forge manim

# Verify
manim --version
```

**Install LaTeX (for mathematical formulas):**
```bash
# Option 1: Full LaTeX distribution (large, ~4GB)
brew install --cask mactex

# Option 2: Minimal LaTeX (recommended, ~100MB)
brew install basictex
sudo tlmgr update --self
sudo tlmgr install standalone preview doublestroke relsize fundus-calligra \
    wasysym physics dvisvgm jknapltx wasy cm-super rsfs

# Add to PATH
export PATH="/Library/TeX/texbin:$PATH"
```

### Installation for ARM macOS (Apple Silicon M1/M2/M3)

**Method 1: Native ARM installation**
```bash
# Install Rosetta 2 if not already installed (for compatibility)
softwareupdate --install-rosetta

# Install Homebrew (ARM native)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Add Homebrew to PATH for ARM
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"

# Install dependencies
brew install python@3.11 py3cairo ffmpeg pango pkg-config

# Create virtual environment
python3 -m venv manim_venv_arm
source manim_venv_arm/bin/activate

# Install manim
pip install --upgrade pip setuptools wheel
pip install manim

# Verify
manim --version
python -c "import manim; print(manim.__version__)"
```

**Method 2: Using miniforge (conda for ARM)**
```bash
# Install miniforge
brew install miniforge

# Initialize
conda init "$(basename "${SHELL}")"

# Restart terminal, then:
conda create -n manim python=3.11
conda activate manim

# Install manim
conda install -c conda-forge manim

# Verify
manim --version
```

**Install LaTeX for ARM:**
```bash
# Install basictex
brew install --cask basictex

# Update tlmgr
sudo tlmgr update --self

# Install required packages
sudo tlmgr install standalone preview doublestroke relsize fundus-calligra \
    wasysym physics dvisvgm jknapltx wasy cm-super rsfs babel-english \
    cbfonts-fd ms everysel

# Add to PATH
echo 'export PATH="/Library/TeX/texbin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Verify Installation

**File: test_installation.py**
```python
from manim import *

class TestInstallation(Scene):
    def construct(self):
        # Text
        text = Text("Manim Installation Success!", font_size=48)
        
        # Math equation
        equation = MathTex(
            r"e^{i\pi} + 1 = 0",
            font_size=72
        )
        equation.next_to(text, DOWN, buff=0.5)
        
        # Animations
        self.play(Write(text))
        self.wait(0.5)
        self.play(Write(equation))
        self.wait(1)
        
        # Transform
        self.play(
            text.animate.scale(0.5).to_edge(UP),
            equation.animate.set_color(BLUE)
        )
        self.wait(1)
```

**Render:**
```bash
# Preview quality (fast)
manim -pql test_installation.py TestInstallation

# High quality
manim -pqh test_installation.py TestInstallation

# 4K quality
manim -pqk test_installation.py TestInstallation
```

**Quality flags:**
- `-ql`: Low quality (480p15)
- `-qm`: Medium quality (720p30)
- `-qh`: High quality (1080p60)
- `-qk`: 4K quality (2160p60)
- `-p`: Preview after rendering
- `-s`: Save last frame as image

**Configuration file: manim.cfg**
```ini
[CLI]
# Default quality
quality = high_quality

# Output directory
media_dir = ./media

# Frame rate
frame_rate = 60

# Resolution
pixel_height = 1080
pixel_width = 1920

# Background color
background_color = WHITE

# Preview
preview = True

# Save sections
save_sections = True
```

---

## Exercise 1: Basic Manim Scene - Shapes and Transformations

**Objective:** Create your first manim animations with basic shapes.

### Task

**File: ex01_basic_shapes.py**
```python
from manim import *

class BasicShapes(Scene):
    def construct(self):
        # Create shapes
        circle = Circle(radius=1, color=BLUE)
        square = Square(side_length=2, color=RED)
        triangle = Triangle(color=GREEN)
        
        # Position shapes
        circle.shift(LEFT * 3)
        square.shift(ORIGIN)
        triangle.shift(RIGHT * 3)
        
        # Animate creation
        self.play(
            Create(circle),
            Create(square),
            Create(triangle),
            run_time=2
        )
        self.wait()
        
        # Transform circle to square
        self.play(Transform(circle, Square(side_length=2, color=BLUE).shift(LEFT * 3)))
        self.wait()
        
        # Rotate and scale
        self.play(
            Rotate(square, PI/4),
            triangle.animate.scale(1.5),
            run_time=1.5
        )
        self.wait()
        
        # Color change
        self.play(
            circle.animate.set_fill(BLUE, opacity=0.5),
            square.animate.set_fill(RED, opacity=0.7),
            triangle.animate.set_fill(GREEN, opacity=0.6)
        )
        self.wait()
        
        # Move all shapes
        self.play(
            circle.animate.shift(UP * 2),
            square.animate.shift(DOWN * 2),
            triangle.animate.shift(UP * 2),
            run_time=1
        )
        self.wait()
        
        # Fade out
        self.play(
            FadeOut(circle),
            FadeOut(square),
            FadeOut(triangle)
        )

class ShapeInterpolation(Scene):
    def construct(self):
        # Create path of shapes
        shapes = VGroup(
            Circle(radius=0.5, color=BLUE),
            Square(side_length=1, color=RED),
            Triangle(color=GREEN),
            Star(color=YELLOW),
            RegularPolygon(n=6, color=PURPLE)
        )
        
        # Start with circle
        current_shape = shapes[0].copy()
        self.play(Create(current_shape))
        self.wait(0.5)
        
        # Morph through all shapes
        for shape in shapes[1:]:
            self.play(Transform(current_shape, shape), run_time=1)
            self.wait(0.5)
        
        self.wait()

class GridAnimation(Scene):
    def construct(self):
        # Create grid of circles
        grid = VGroup(*[
            VGroup(*[
                Circle(radius=0.2, color=BLUE, fill_opacity=0.5)
                .shift(RIGHT * x + UP * y)
                for x in range(-3, 4)
            ])
            for y in range(-2, 3)
        ])
        
        # Animate grid creation with lag
        self.play(LaggedStart(*[Create(circle) for row in grid for circle in row], lag_ratio=0.1))
        self.wait()
        
        # Wave animation
        self.play(LaggedStart(
            *[circle.animate.scale(1.5).set_color(RED) for row in grid for circle in row],
            lag_ratio=0.05
        ))
        self.wait()
        
        # Fade out
        self.play(FadeOut(grid))
```

**Render:**
```bash
manim -pqh ex01_basic_shapes.py BasicShapes
manim -pqh ex01_basic_shapes.py ShapeInterpolation
manim -pqh ex01_basic_shapes.py GridAnimation
```

---

## Exercise 2: Mathematical Equations and LaTeX

**Objective:** Render beautiful mathematical equations with transformations.

### Task

**File: ex02_equations.py**
```python
from manim import *

class EquationAnimation(Scene):
    def construct(self):
        # Title
        title = Text("Mathematical Beauty", font_size=48)
        self.play(Write(title))
        self.play(title.animate.to_edge(UP))
        self.wait()
        
        # Pythagorean theorem
        pythagoras = MathTex(
            r"a^2", r"+", r"b^2", r"=", r"c^2",
            font_size=60
        )
        
        self.play(Write(pythagoras))
        self.wait()
        
        # Highlight parts
        self.play(pythagoras[0].animate.set_color(RED))
        self.wait(0.3)
        self.play(pythagoras[2].animate.set_color(BLUE))
        self.wait(0.3)
        self.play(pythagoras[4].animate.set_color(GREEN))
        self.wait()
        
        # Euler's identity
        euler = MathTex(
            r"e^{i\pi} + 1 = 0",
            font_size=60
        )
        
        self.play(Transform(pythagoras, euler))
        self.wait(2)
        
        self.play(FadeOut(pythagoras), FadeOut(title))

class QuadraticFormula(Scene):
    def construct(self):
        # Build equation step by step
        eq1 = MathTex(r"ax^2 + bx + c = 0")
        self.play(Write(eq1))
        self.wait()
        
        # Show derivation steps
        eq2 = MathTex(r"x^2 + \frac{b}{a}x + \frac{c}{a} = 0")
        self.play(Transform(eq1, eq2))
        self.wait()
        
        eq3 = MathTex(r"x^2 + \frac{b}{a}x = -\frac{c}{a}")
        self.play(Transform(eq1, eq3))
        self.wait()
        
        # Complete the square
        eq4 = MathTex(r"\left(x + \frac{b}{2a}\right)^2 = \frac{b^2 - 4ac}{4a^2}")
        self.play(Transform(eq1, eq4))
        self.wait()
        
        # Final formula
        final = MathTex(
            r"x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}",
            font_size=72
        )
        final.set_color_by_gradient(BLUE, GREEN)
        
        self.play(Transform(eq1, final))
        self.wait(2)
        
        # Create box around formula
        box = SurroundingRectangle(eq1, color=YELLOW, buff=0.3)
        self.play(Create(box))
        self.wait()

class CalculusDerivative(Scene):
    def construct(self):
        # Title
        title = Text("Derivative Definition", font_size=42)
        title.to_edge(UP)
        self.play(Write(title))
        
        # Derivative definition
        derivative = MathTex(
            r"f'(x) = \lim_{h \to 0} \frac{f(x+h) - f(x)}{h}",
            font_size=60
        )
        
        self.play(Write(derivative))
        self.wait(2)
        
        # Example: derivative of x^2
        self.play(derivative.animate.scale(0.7).to_edge(LEFT))
        
        example_title = Text("Example: f(x) = x²", font_size=36)
        example_title.next_to(derivative, DOWN, buff=1)
        self.play(Write(example_title))
        
        steps = VGroup(
            MathTex(r"f'(x) = \lim_{h \to 0} \frac{(x+h)^2 - x^2}{h}"),
            MathTex(r"= \lim_{h \to 0} \frac{x^2 + 2xh + h^2 - x^2}{h}"),
            MathTex(r"= \lim_{h \to 0} \frac{2xh + h^2}{h}"),
            MathTex(r"= \lim_{h \to 0} (2x + h)"),
            MathTex(r"= 2x", color=GREEN)
        )
        
        steps.arrange(DOWN, aligned_edge=LEFT, buff=0.4)
        steps.next_to(example_title, DOWN, buff=0.5)
        steps.scale(0.8)
        
        for step in steps:
            self.play(Write(step))
            self.wait(0.8)
        
        self.wait(2)

class MatrixOperations(Scene):
    def construct(self):
        # Matrix multiplication
        title = Text("Matrix Multiplication", font_size=42)
        title.to_edge(UP)
        self.play(Write(title))
        
        # Define matrices
        matrix_a = Matrix([
            ["a_{11}", "a_{12}"],
            ["a_{21}", "a_{22}"]
        ])
        
        times = MathTex(r"\times")
        
        matrix_b = Matrix([
            ["b_{11}", "b_{12}"],
            ["b_{21}", "b_{22}"]
        ])
        
        equals = MathTex(r"=")
        
        matrix_c = Matrix([
            ["c_{11}", "c_{12}"],
            ["c_{21}", "c_{22}"]
        ])
        
        # Arrange
        matrices = VGroup(matrix_a, times, matrix_b, equals, matrix_c)
        matrices.arrange(RIGHT, buff=0.5)
        matrices.move_to(ORIGIN)
        
        self.play(Write(matrices))
        self.wait()
        
        # Show one element calculation
        self.play(matrices.animate.scale(0.6).to_edge(UP).shift(DOWN))
        
        calc = MathTex(
            r"c_{11} = a_{11} \cdot b_{11} + a_{12} \cdot b_{21}",
            font_size=48
        )
        calc.move_to(ORIGIN)
        
        self.play(Write(calc))
        self.wait(2)
```

**Render:**
```bash
manim -pqh ex02_equations.py EquationAnimation
manim -pqh ex02_equations.py QuadraticFormula
manim -pqh ex02_equations.py CalculusDerivative
manim -pqh ex02_equations.py MatrixOperations
```

---

## Exercise 3: Function Graphing and Transformations

**Objective:** Plot functions and animate transformations.

### Task

**File: ex03_function_plots.py**
```python
from manim import *
import numpy as np

class BasicFunctionPlot(Scene):
    def construct(self):
        # Create axes
        axes = Axes(
            x_range=[-5, 5, 1],
            y_range=[-3, 3, 1],
            x_length=10,
            y_length=6,
            axis_config={"color": BLUE},
            tips=False
        )
        
        # Labels
        axes_labels = axes.get_axis_labels(x_label="x", y_label="f(x)")
        
        # Plot function
        graph = axes.plot(lambda x: np.sin(x), color=RED, x_range=[-5, 5])
        graph_label = axes.get_graph_label(graph, label="f(x) = \\sin(x)")
        
        # Animate
        self.play(Create(axes), Write(axes_labels))
        self.play(Create(graph), Write(graph_label))
        self.wait(2)

class FunctionTransformations(Scene):
    def construct(self):
        # Create axes
        axes = Axes(
            x_range=[-4, 4, 1],
            y_range=[-2, 4, 1],
            x_length=10,
            y_length=7,
            axis_config={"color": GREY}
        )
        
        axes_labels = axes.get_axis_labels()
        
        self.play(Create(axes), Write(axes_labels))
        
        # Original function
        func1 = axes.plot(lambda x: x**2, color=BLUE, x_range=[-2, 2])
        label1 = MathTex("f(x) = x^2", color=BLUE).to_edge(UR)
        
        self.play(Create(func1), Write(label1))
        self.wait()
        
        # Vertical shift
        func2 = axes.plot(lambda x: x**2 + 1, color=RED, x_range=[-2, 2])
        label2 = MathTex("f(x) = x^2 + 1", color=RED).to_edge(UR)
        
        self.play(
            Transform(func1, func2),
            Transform(label1, label2)
        )
        self.wait()
        
        # Horizontal shift
        func3 = axes.plot(lambda x: (x-1)**2, color=GREEN, x_range=[-1, 3])
        label3 = MathTex("f(x) = (x-1)^2", color=GREEN).to_edge(UR)
        
        self.play(
            Transform(func1, func3),
            Transform(label1, label3)
        )
        self.wait()
        
        # Vertical stretch
        func4 = axes.plot(lambda x: 2*x**2, color=YELLOW, x_range=[-1.5, 1.5])
        label4 = MathTex("f(x) = 2x^2", color=YELLOW).to_edge(UR)
        
        self.play(
            Transform(func1, func4),
            Transform(label1, label4)
        )
        self.wait()
        
        # Reflection
        func5 = axes.plot(lambda x: -x**2, color=PURPLE, x_range=[-2, 2])
        label5 = MathTex("f(x) = -x^2", color=PURPLE).to_edge(UR)
        
        self.play(
            Transform(func1, func5),
            Transform(label1, label5)
        )
        self.wait(2)

class DerivativeVisualization(Scene):
    def construct(self):
        # Axes
        axes = Axes(
            x_range=[-1, 5, 1],
            y_range=[-1, 10, 2],
            x_length=9,
            y_length=6
        )
        axes_labels = axes.get_axis_labels()
        
        # Function
        graph = axes.plot(lambda x: x**2, color=BLUE, x_range=[0, 3])
        graph_label = axes.get_graph_label(graph, label="f(x) = x^2")
        
        self.play(Create(axes), Write(axes_labels))
        self.play(Create(graph), Write(graph_label))
        self.wait()
        
        # Moving point
        x_tracker = ValueTracker(1)
        
        def get_point():
            return axes.c2p(x_tracker.get_value(), x_tracker.get_value()**2)
        
        dot = always_redraw(lambda: Dot(get_point(), color=RED))
        
        # Tangent line
        def get_tangent():
            x = x_tracker.get_value()
            slope = 2 * x  # Derivative of x^2
            point = axes.c2p(x, x**2)
            
            # Line endpoints
            dx = 1.5
            x_start = x - dx
            x_end = x + dx
            y_start = x**2 + slope * (-dx)
            y_end = x**2 + slope * dx
            
            start = axes.c2p(x_start, y_start)
            end = axes.c2p(x_end, y_end)
            
            return Line(start, end, color=YELLOW)
        
        tangent = always_redraw(get_tangent)
        
        # Slope label
        slope_label = always_redraw(lambda: MathTex(
            f"f'({x_tracker.get_value():.1f}) = {2*x_tracker.get_value():.1f}",
            font_size=36
        ).to_edge(UR))
        
        self.play(Create(dot), Create(tangent), Write(slope_label))
        self.wait()
        
        # Animate point moving
        self.play(x_tracker.animate.set_value(2.5), run_time=3, rate_func=linear)
        self.wait()
        
        self.play(x_tracker.animate.set_value(0.5), run_time=3, rate_func=linear)
        self.wait(2)

class IntegralVisualization(Scene):
    def construct(self):
        axes = Axes(
            x_range=[0, 4, 1],
            y_range=[0, 10, 2],
            x_length=9,
            y_length=6
        )
        axes_labels = axes.get_axis_labels(x_label="x", y_label="f(x)")
        
        # Function
        graph = axes.plot(lambda x: x**2, color=BLUE, x_range=[0, 3])
        graph_label = axes.get_graph_label(graph, label="f(x) = x^2")
        
        self.play(Create(axes), Write(axes_labels))
        self.play(Create(graph), Write(graph_label))
        self.wait()
        
        # Riemann sum
        n_rects = 6
        rects = axes.get_riemann_rectangles(
            graph,
            x_range=[0, 3],
            dx=(3-0)/n_rects,
            color=(BLUE, GREEN),
            fill_opacity=0.5
        )
        
        self.play(Create(rects))
        self.wait()
        
        # Increase rectangles
        for n in [12, 24, 48]:
            new_rects = axes.get_riemann_rectangles(
                graph,
                x_range=[0, 3],
                dx=(3-0)/n,
                color=(BLUE, GREEN),
                fill_opacity=0.5
            )
            self.play(Transform(rects, new_rects), run_time=1.5)
            self.wait(0.5)
        
        # Show integral value
        integral_formula = MathTex(
            r"\int_0^3 x^2 \, dx = \left[\frac{x^3}{3}\right]_0^3 = 9",
            font_size=42
        )
        integral_formula.to_edge(DOWN)
        
        self.play(Write(integral_formula))
        self.wait(2)
```

**Render:**
```bash
manim -pqh ex03_function_plots.py BasicFunctionPlot
manim -pqh ex03_function_plots.py FunctionTransformations
manim -pqh ex03_function_plots.py DerivativeVisualization
manim -pqh ex03_function_plots.py IntegralVisualization
```

---

## Exercise 4: Data Visualization - Integrating Real Data

**Objective:** Import and visualize real data (CSV, NumPy arrays) with manim.

### Task

**File: ex04_data_visualization.py**
```python
from manim import *
import numpy as np
import pandas as pd

class BarChartAnimation(Scene):
    def construct(self):
        # Sample data
        data = {"Mon": 20, "Tue": 35, "Wed": 28, "Thu": 42, "Fri": 55, "Sat": 48, "Sun": 30}
        
        # Create bar chart
        chart = BarChart(
            values=list(data.values()),
            bar_names=list(data.keys()),
            y_range=[0, 60, 10],
            y_length=6,
            x_length=10,
            x_axis_config={"font_size": 36},
            bar_colors=[BLUE, GREEN, RED, YELLOW, PURPLE, ORANGE, PINK]
        )
        
        title = Text("Weekly Activity", font_size=48)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(chart))
        self.wait()
        
        # Highlight maximum
        max_idx = list(data.values()).index(max(data.values()))
        self.play(chart.bars[max_idx].animate.set_fill(GREEN, opacity=1))
        self.wait(2)

class LineChartFromData(Scene):
    def construct(self):
        # Generate data
        x_data = np.linspace(0, 10, 100)
        y_data = np.sin(x_data) + np.random.normal(0, 0.1, 100)
        
        # Create axes
        axes = Axes(
            x_range=[0, 10, 2],
            y_range=[-2, 2, 0.5],
            x_length=10,
            y_length=6,
            tips=False
        )
        axes_labels = axes.get_axis_labels()
        
        # Plot data points
        points = VGroup(*[
            Dot(axes.c2p(x, y), radius=0.03, color=BLUE)
            for x, y in zip(x_data, y_data)
        ])
        
        # Fitted curve
        fitted_curve = axes.plot(lambda x: np.sin(x), color=RED, x_range=[0, 10])
        
        title = Text("Data with Fitted Curve", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes), Write(axes_labels))
        self.play(Create(points, lag_ratio=0.01))
        self.wait()
        self.play(Create(fitted_curve))
        self.wait(2)

class RealDataVisualization(Scene):
    """Visualize real CSV data"""
    
    def construct(self):
        # Create sample CSV data
        np.random.seed(42)
        dates = pd.date_range('2024-01-01', periods=30)
        values = 100 + np.cumsum(np.random.randn(30) * 5)
        
        df = pd.DataFrame({'date': dates, 'value': values})
        df.to_csv('sample_data.csv', index=False)
        
        # Load data
        data = pd.read_csv('sample_data.csv')
        y_values = data['value'].values
        x_values = np.arange(len(y_values))
        
        # Create axes
        axes = Axes(
            x_range=[0, len(y_values), 5],
            y_range=[min(y_values)-10, max(y_values)+10, 20],
            x_length=11,
            y_length=6,
            tips=False
        )
        
        # Plot line
        points_coords = [axes.c2p(x, y) for x, y in zip(x_values, y_values)]
        line_graph = VMobject(color=BLUE)
        line_graph.set_points_smoothly(points_coords)
        
        # Moving dot
        dot = Dot(points_coords[0], color=RED)
        
        # Value label
        value_label = always_redraw(lambda: DecimalNumber(
            y_values[0], num_decimal_places=2, font_size=36
        ).next_to(dot, UP))
        
        title = Text("Time Series Data", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes))
        self.play(Create(line_graph), run_time=3)
        self.wait()
        
        # Animate dot moving along curve
        self.add(dot, value_label)
        
        for i in range(len(points_coords)):
            if i > 0:
                self.play(
                    dot.animate.move_to(points_coords[i]),
                    ChangeDecimalToValue(value_label.submobjects[0], y_values[i]),
                    run_time=0.1,
                    rate_func=linear
                )
        
        self.wait(2)

class HeatmapVisualization(Scene):
    def construct(self):
        # Create data matrix
        data = np.random.rand(10, 10)
        
        # Create heatmap
        squares = VGroup()
        for i in range(10):
            for j in range(10):
                value = data[i, j]
                color = interpolate_color(BLUE, RED, value)
                square = Square(side_length=0.6, fill_color=color, fill_opacity=0.8)
                square.move_to(RIGHT * (j - 4.5) * 0.65 + UP * (4.5 - i) * 0.65)
                squares.add(square)
        
        title = Text("Heatmap Visualization", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(LaggedStart(*[Create(sq) for sq in squares], lag_ratio=0.02))
        self.wait(2)
        
        # Add colorbar
        colorbar = Rectangle(height=5, width=0.5, fill_opacity=1)
        colorbar.set_color_by_gradient(BLUE, RED)
        colorbar.to_edge(RIGHT, buff=0.5)
        
        cbar_label = Text("Value", font_size=24).next_to(colorbar, DOWN)
        
        self.play(Create(colorbar), Write(cbar_label))
        self.wait(2)

class ScatterPlotWithRegression(Scene):
    def construct(self):
        # Generate correlated data
        np.random.seed(42)
        x_data = np.linspace(0, 10, 50)
        y_data = 2 * x_data + 5 + np.random.randn(50) * 3
        
        # Create axes
        axes = Axes(
            x_range=[0, 10, 2],
            y_range=[0, 30, 5],
            x_length=9,
            y_length=6
        )
        axes_labels = axes.get_axis_labels(x_label="X", y_label="Y")
        
        # Scatter points
        points = VGroup(*[
            Dot(axes.c2p(x, y), radius=0.05, color=BLUE, fill_opacity=0.7)
            for x, y in zip(x_data, y_data)
        ])
        
        # Regression line (using numpy)
        coeffs = np.polyfit(x_data, y_data, 1)
        regression_line = axes.plot(
            lambda x: coeffs[0] * x + coeffs[1],
            color=RED,
            x_range=[0, 10]
        )
        
        equation = MathTex(
            f"y = {coeffs[0]:.2f}x + {coeffs[1]:.2f}",
            font_size=36,
            color=RED
        ).to_corner(UR)
        
        title = Text("Scatter Plot with Regression", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes), Write(axes_labels))
        self.play(LaggedStart(*[Create(pt) for pt in points], lag_ratio=0.05))
        self.wait()
        self.play(Create(regression_line), Write(equation))
        self.wait(2)
```

**Generate data file for testing:**
```python
# generate_data.py
import numpy as np
import pandas as pd

# Time series data
dates = pd.date_range('2024-01-01', periods=100)
values = 100 + np.cumsum(np.random.randn(100) * 5)
df = pd.DataFrame({'date': dates, 'value': values})
df.to_csv('timeseries_data.csv', index=False)

# Stock-like data
df_stock = pd.DataFrame({
    'date': dates,
    'open': values + np.random.randn(100),
    'close': values + np.random.randn(100),
    'high': values + np.abs(np.random.randn(100) * 2),
    'low': values - np.abs(np.random.randn(100) * 2),
    'volume': np.random.randint(1000, 10000, 100)
})
df_stock.to_csv('stock_data.csv', index=False)

print("Data files generated!")
```

**Render:**
```bash
python generate_data.py
manim -pqh ex04_data_visualization.py BarChartAnimation
manim -pqh ex04_data_visualization.py LineChartFromData
manim -pqh ex04_data_visualization.py RealDataVisualization
manim -pqh ex04_data_visualization.py HeatmapVisualization
manim -pqh ex04_data_visualization.py ScatterPlotWithRegression
```

---

## Exercise 5: Partial Rendering - Sections and Efficient Workflow

**Objective:** Learn to render only specific parts of scenes for efficient development.

### Theory
Manim supports **sections** to break animations into parts. This allows:
- Rendering only specific sections
- Iterating quickly during development
- Managing complex scenes

### Task

**File: ex05_sections.py**
```python
from manim import *

class SectionsDemo(Scene):
    def construct(self):
        # Section 1: Introduction
        self.next_section("Introduction", skip_animations=False)
        
        title = Text("Scene Sections Demo", font_size=48)
        subtitle = Text("Efficient Rendering Workflow", font_size=32)
        subtitle.next_to(title, DOWN)
        
        self.play(Write(title))
        self.play(FadeIn(subtitle))
        self.wait()
        
        self.play(FadeOut(title), FadeOut(subtitle))
        
        # Section 2: Shapes
        self.next_section("Shapes", skip_animations=False)
        
        shapes_title = Text("Section 1: Shapes", font_size=36)
        shapes_title.to_edge(UP)
        self.play(Write(shapes_title))
        
        circle = Circle(radius=1.5, color=BLUE)
        square = Square(side_length=3, color=RED)
        
        self.play(Create(circle))
        self.wait(0.5)
        self.play(Transform(circle, square))
        self.wait()
        
        self.play(FadeOut(circle), FadeOut(shapes_title))
        
        # Section 3: Equations
        self.next_section("Equations", skip_animations=False)
        
        eq_title = Text("Section 2: Equations", font_size=36)
        eq_title.to_edge(UP)
        self.play(Write(eq_title))
        
        equation = MathTex(r"e^{i\pi} + 1 = 0", font_size=72)
        self.play(Write(equation))
        self.wait()
        
        self.play(equation.animate.set_color_by_gradient(BLUE, GREEN, RED))
        self.wait()
        
        self.play(FadeOut(equation), FadeOut(eq_title))
        
        # Section 4: Finale
        self.next_section("Finale", skip_animations=False)
        
        finale_text = Text("The End!", font_size=64)
        finale_text.set_color_by_gradient(PURPLE, PINK)
        
        self.play(Write(finale_text))
        self.play(finale_text.animate.scale(1.5))
        self.wait()
        
        self.play(FadeOut(finale_text))

class ComplexSceneWithSections(Scene):
    def construct(self):
        # Section: Setup
        self.next_section("Setup")
        axes = Axes(x_range=[-3, 3], y_range=[-3, 3])
        self.play(Create(axes))
        
        # Section: Function 1
        self.next_section("Function1")
        f1 = axes.plot(lambda x: x**2, color=BLUE)
        label1 = axes.get_graph_label(f1, label="x^2")
        self.play(Create(f1), Write(label1))
        self.wait()
        
        # Section: Function 2
        self.next_section("Function2")
        f2 = axes.plot(lambda x: np.sin(x)*2, color=RED)
        label2 = axes.get_graph_label(f2, label="2\\sin(x)", x_val=2)
        self.play(Create(f2), Write(label2))
        self.wait()
        
        # Section: Cleanup
        self.next_section("Cleanup")
        self.play(*[FadeOut(mob) for mob in self.mobjects])
```

**Render specific sections:**
```bash
# Render all sections
manim -pqh ex05_sections.py SectionsDemo

# Render only "Shapes" section
manim -pqh --section_names "Shapes" ex05_sections.py SectionsDemo

# Render "Equations" and "Finale" sections
manim -pqh --section_names "Equations,Finale" ex05_sections.py SectionsDemo

# Skip "Introduction" section
manim -pqh --skip_sections "Introduction" ex05_sections.py SectionsDemo
```

**Advanced: Conditional sections**
```python
class DevelopmentWorkflow(Scene):
    def construct(self):
        # During development, skip slow sections
        DEVELOPMENT_MODE = True
        
        self.next_section("ExpensiveAnimation", 
                         skip_animations=DEVELOPMENT_MODE)
        
        # This would take 30 seconds
        for i in range(100):
            circle = Circle(radius=0.1)
            self.play(Create(circle), run_time=0.3)
            self.remove(circle)
        
        # Always render this
        self.next_section("ImportantPart", skip_animations=False)
        
        final_text = Text("Important Result")
        self.play(Write(final_text))
        self.wait(2)
```

---

## Exercise 6: Custom Animations and Updaters

**Objective:** Create custom animations and use updaters for dynamic content.

### Task

**File: ex06_custom_animations.py**
```python
from manim import *

class CustomAnimation(Animation):
    """Custom spiral animation"""
    
    def __init__(self, mobject, **kwargs):
        super().__init__(mobject, **kwargs)
        
    def interpolate_mobject(self, alpha):
        # alpha goes from 0 to 1
        angle = alpha * 4 * PI
        radius = alpha * 2
        
        x = radius * np.cos(angle)
        y = radius * np.sin(angle)
        
        self.mobject.move_to(RIGHT * x + UP * y)
        self.mobject.set_color(interpolate_color(BLUE, RED, alpha))

class CustomAnimationDemo(Scene):
    def construct(self):
        dot = Dot(color=BLUE)
        
        self.add(dot)
        self.play(CustomAnimation(dot), run_time=3)
        self.wait()

class UpdaterExample(Scene):
    def construct(self):
        # Moving dot
        dot = Dot(color=BLUE)
        dot.move_to(LEFT * 3)
        
        # Tracker for position
        tracker = ValueTracker(-3)
        
        # Add updater to dot
        dot.add_updater(lambda m: m.move_to(RIGHT * tracker.get_value()))
        
        # Trail effect
        trail = TracedPath(dot.get_center, stroke_color=BLUE, stroke_opacity=0.5)
        
        # Label that follows
        label = always_redraw(lambda: DecimalNumber(
            tracker.get_value(),
            num_decimal_places=2,
            font_size=36
        ).next_to(dot, UP))
        
        self.add(dot, trail, label)
        
        # Animate tracker
        self.play(tracker.animate.set_value(3), run_time=4, rate_func=smooth)
        self.wait()
        
        # Cleanup updater
        dot.clear_updaters()

class RotatingSquares(Scene):
    def construct(self):
        # Create squares
        squares = VGroup(*[
            Square(side_length=2 - 0.3*i, color=interpolate_color(BLUE, RED, i/5))
            for i in range(5)
        ])
        
        # Add rotation updater to each
        for i, square in enumerate(squares):
            square.add_updater(lambda m, dt, i=i: m.rotate(
                dt * (i + 1) * 0.5
            ))
        
        self.add(squares)
        self.wait(5)
        
        # Stop rotation
        for square in squares:
            square.clear_updaters()
        
        self.wait()

class PendulumSimulation(Scene):
    def construct(self):
        # Pivot point
        pivot = Dot(UP * 2, color=WHITE)
        
        # Angle tracker
        angle_tracker = ValueTracker(PI/4)
        length = 3
        
        # Pendulum bob
        bob = always_redraw(lambda: Dot(
            pivot.get_center() + 
            RIGHT * length * np.sin(angle_tracker.get_value()) +
            DOWN * length * np.cos(angle_tracker.get_value()),
            radius=0.2,
            color=BLUE
        ))
        
        # String
        string = always_redraw(lambda: Line(
            pivot.get_center(),
            bob.get_center(),
            color=WHITE
        ))
        
        # Angle arc
        angle_arc = always_redraw(lambda: Arc(
            radius=0.5,
            start_angle=-PI/2,
            angle=angle_tracker.get_value(),
            color=YELLOW
        ).move_arc_center_to(pivot.get_center()))
        
        # Trail
        trail = TracedPath(bob.get_center, stroke_color=RED, stroke_opacity=0.3)
        
        self.add(pivot, string, bob, angle_arc, trail)
        
        # Simulate pendulum motion
        for _ in range(3):
            self.play(
                angle_tracker.animate.set_value(-PI/4),
                run_time=2,
                rate_func=there_and_back
            )
        
        self.wait()

class WaveSimulation(Scene):
    def construct(self):
        # Create wave
        axes = Axes(
            x_range=[0, 10, 1],
            y_range=[-2, 2, 1],
            x_length=11,
            y_length=5
        )
        
        time_tracker = ValueTracker(0)
        
        # Wave function
        wave = always_redraw(lambda: axes.plot(
            lambda x: np.sin(2*PI*(x - time_tracker.get_value())),
            color=BLUE,
            x_range=[0, 10]
        ))
        
        # Time label
        time_label = always_redraw(lambda: MathTex(
            f"t = {time_tracker.get_value():.2f}",
            font_size=36
        ).to_corner(UR))
        
        self.add(axes, wave, time_label)
        
        # Animate wave
        self.play(
            time_tracker.animate.set_value(5),
            run_time=5,
            rate_func=linear
        )
        
        self.wait()

class ParticleSystem(Scene):
    def construct(self):
        # Create particles
        n_particles = 50
        particles = VGroup(*[
            Dot(radius=0.05, color=random_bright_color())
            for _ in range(n_particles)
        ])
        
        # Random initial positions
        for particle in particles:
            particle.move_to(
                RIGHT * np.random.uniform(-5, 5) +
                UP * np.random.uniform(-3, 3)
            )
        
        # Add velocity attribute
        for particle in particles:
            particle.velocity = np.array([
                np.random.uniform(-1, 1),
                np.random.uniform(-1, 1),
                0
            ])
        
        # Updater for particle movement
        def update_particle(particle, dt):
            # Update position
            particle.shift(particle.velocity * dt)
            
            # Bounce off walls
            if abs(particle.get_center()[0]) > 6:
                particle.velocity[0] *= -1
            if abs(particle.get_center()[1]) > 3.5:
                particle.velocity[1] *= -1
        
        for particle in particles:
            particle.add_updater(update_particle)
        
        self.add(particles)
        self.wait(10)
        
        # Stop particles
        for particle in particles:
            particle.clear_updaters()
        
        self.wait()
```

**Render:**
```bash
manim -pqh ex06_custom_animations.py CustomAnimationDemo
manim -pqh ex06_custom_animations.py UpdaterExample
manim -pqh ex06_custom_animations.py RotatingSquares
manim -pqh ex06_custom_animations.py PendulumSimulation
manim -pqh ex06_custom_animations.py WaveSimulation
manim -pqh ex06_custom_animations.py ParticleSystem
```

---

## Exercise 7: 3D Animations

**Objective:** Create 3D scenes with camera movements.

### Task

**File: ex07_3d_scenes.py**
```python
from manim import *

class ThreeDShapes(ThreeDScene):
    def construct(self):
        # Set camera
        self.set_camera_orientation(phi=75 * DEGREES, theta=30 * DEGREES)
        
        # Create 3D shapes
        sphere = Sphere(radius=1, color=BLUE)
        sphere.shift(LEFT * 2)
        
        cube = Cube(side_length=2, color=RED)
        cube.shift(RIGHT * 2)
        
        # Axes
        axes = ThreeDAxes()
        
        self.play(Create(axes))
        self.play(Create(sphere), Create(cube))
        
        # Rotate camera
        self.begin_ambient_camera_rotation(rate=0.3)
        self.wait(5)
        self.stop_ambient_camera_rotation()
        
        self.wait()

class ParametricSurface3D(ThreeDScene):
    def construct(self):
        self.set_camera_orientation(phi=75 * DEGREES, theta=45 * DEGREES)
        
        # Create parametric surface
        surface = Surface(
            lambda u, v: np.array([
                u,
                v,
                np.sin(u) * np.cos(v)
            ]),
            u_range=[-3, 3],
            v_range=[-3, 3],
            resolution=(30, 30),
            fill_opacity=0.8
        )
        
        surface.set_color_by_gradient(BLUE, GREEN, RED)
        
        axes = ThreeDAxes()
        
        self.play(Create(axes))
        self.play(Create(surface), run_time=3)
        
        # Rotate view
        self.move_camera(phi=45*DEGREES, theta=60*DEGREES, run_time=3)
        self.wait()
        
        # Zoom
        self.move_camera(frame_center=[0, 0, 1], run_time=2)
        self.wait()

class VectorField3D(ThreeDScene):
    def construct(self):
        self.set_camera_orientation(phi=70 * DEGREES, theta=45 * DEGREES)
        
        # Create 3D vector field
        def vector_function(pos):
            x, y, z = pos
            return np.array([
                -y,
                x,
                -z * 0.5
            ])
        
        field = ArrowVectorField(
            vector_function,
            x_range=[-3, 3, 1],
            y_range=[-3, 3, 1],
            z_range=[-3, 3, 1],
            length_func=lambda norm: 0.5 * sigmoid(norm)
        )
        
        self.play(Create(field), run_time=4)
        
        # Rotate camera
        self.begin_ambient_camera_rotation(rate=0.2)
        self.wait(8)
        self.stop_ambient_camera_rotation()

class RotatingFunction(ThreeDScene):
    def construct(self):
        self.set_camera_orientation(phi=75 * DEGREES, theta=30 * DEGREES)
        
        axes = ThreeDAxes()
        
        # Function curve
        curve = ParametricFunction(
            lambda t: np.array([
                t,
                0,
                t**2
            ]),
            t_range=[-2, 2],
            color=BLUE
        )
        
        # Surface of revolution
        surface = Surface(
            lambda u, v: np.array([
                u * np.cos(v),
                u * np.sin(v),
                u**2
            ]),
            u_range=[-2, 2],
            v_range=[0, TAU],
            resolution=(40, 40),
            fill_opacity=0.6
        )
        
        surface.set_color_by_gradient(BLUE, GREEN)
        
        self.play(Create(axes))
        self.play(Create(curve))
        self.wait()
        
        # Rotate to create surface
        self.play(Create(surface), run_time=4)
        
        # Rotate view
        self.move_camera(phi=45*DEGREES, theta=70*DEGREES, run_time=3)
        self.begin_ambient_camera_rotation(rate=0.1)
        self.wait(5)
        self.stop_ambient_camera_rotation()
```

---

## Exercise 8: Integrating Custom Data to Manim

**Objective:** Create a complete workflow for visualizing your own data/plots in manim.

### Task

**File: ex08_custom_data_integration.py**
```python
from manim import *
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from io import BytesIO
from PIL import Image

class DataPipeline:
    """Helper class for data processing and preparation"""
    
    @staticmethod
    def load_csv(filepath):
        """Load CSV data"""
        return pd.read_csv(filepath)
    
    @staticmethod
    def create_matplotlib_plot(data, title="Plot"):
        """Create matplotlib plot and return as numpy array"""
        fig, ax = plt.subplots(figsize=(10, 6), dpi=100)
        ax.plot(data)
        ax.set_title(title)
        ax.grid(True)
        
        # Convert to numpy array
        buf = BytesIO()
        plt.savefig(buf, format='png', bbox_inches='tight', facecolor='white')
        buf.seek(0)
        img = Image.open(buf)
        img_array = np.array(img)
        plt.close()
        
        return img_array

class PlotIntegration(Scene):
    def construct(self):
        # Generate data
        x = np.linspace(0, 10, 100)
        y = np.sin(x) * np.exp(-x/10)
        
        # Create matplotlib plot
        pipeline = DataPipeline()
        img_array = pipeline.create_matplotlib_plot(y, "Damped Sine Wave")
        
        # Convert to ImageMobject
        img = ImageMobject(img_array)
        img.scale(0.8)
        
        title = Text("Imported Matplotlib Plot", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(FadeIn(img))
        self.wait(2)

class CSVToManim(Scene):
    def construct(self):
        # Create sample CSV
        dates = pd.date_range('2024-01-01', periods=50)
        values = 100 + np.cumsum(np.random.randn(50) * 2)
        df = pd.DataFrame({'date': dates, 'value': values})
        df.to_csv('sample_timeseries.csv', index=False)
        
        # Load data
        data = pd.read_csv('sample_timeseries.csv')
        values = data['value'].values
        
        # Create manim visualization
        axes = Axes(
            x_range=[0, len(values), 10],
            y_range=[min(values)-5, max(values)+5, 10],
            x_length=10,
            y_length=6,
            tips=False
        )
        axes_labels = axes.get_axis_labels(x_label="Days", y_label="Value")
        
        # Convert data to points
        points = [axes.c2p(i, val) for i, val in enumerate(values)]
        
        # Create line
        line = VMobject(color=BLUE)
        line.set_points_smoothly(points)
        
        # Area under curve
        area = axes.get_area(
            axes.plot(lambda x: np.interp(x, range(len(values)), values), 
                     x_range=[0, len(values)-1]),
            x_range=[0, len(values)-1],
            color=BLUE,
            opacity=0.3
        )
        
        # Statistics
        stats = VGroup(
            Text(f"Mean: {np.mean(values):.2f}", font_size=24),
            Text(f"Std: {np.std(values):.2f}", font_size=24),
            Text(f"Min: {np.min(values):.2f}", font_size=24),
            Text(f"Max: {np.max(values):.2f}", font_size=24)
        )
        stats.arrange(DOWN, aligned_edge=LEFT)
        stats.to_corner(UR)
        
        title = Text("CSV Data Visualization", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes), Write(axes_labels))
        self.play(Create(line), run_time=2)
        self.play(FadeIn(area))
        self.play(Write(stats))
        self.wait(2)

class NumpyArrayVisualization(Scene):
    def construct(self):
        # Create 2D numpy array (e.g., correlation matrix)
        n = 10
        matrix = np.random.rand(n, n)
        matrix = (matrix + matrix.T) / 2  # Make symmetric
        
        # Create heatmap
        heatmap = VGroup()
        cell_size = 0.6
        
        for i in range(n):
            for j in range(n):
                value = matrix[i, j]
                color = interpolate_color(BLUE, RED, value)
                
                cell = Square(
                    side_length=cell_size,
                    fill_color=color,
                    fill_opacity=0.8,
                    stroke_width=1
                )
                cell.move_to(
                    RIGHT * (j - n/2) * (cell_size + 0.05) +
                    UP * (n/2 - i) * (cell_size + 0.05)
                )
                
                # Add value text
                value_text = Text(f"{value:.2f}", font_size=12)
                value_text.move_to(cell.get_center())
                
                heatmap.add(VGroup(cell, value_text))
        
        title = Text("Correlation Matrix Heatmap", font_size=38)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(LaggedStart(
            *[Create(cell[0]) for cell in heatmap],
            lag_ratio=0.01
        ))
        self.play(LaggedStart(
            *[Write(cell[1]) for cell in heatmap],
            lag_ratio=0.01
        ))
        self.wait(2)

class MultipleDataSources(Scene):
    def construct(self):
        # Simulate multiple data sources
        data1 = np.random.randn(100).cumsum()
        data2 = np.random.randn(100).cumsum()
        data3 = np.random.randn(100).cumsum()
        
        # Create axes
        axes = Axes(
            x_range=[0, 100, 20],
            y_range=[-20, 20, 10],
            x_length=10,
            y_length=6
        )
        axes_labels = axes.get_axis_labels()
        
        # Plot multiple series
        line1 = axes.plot_line_graph(
            range(len(data1)), data1,
            line_color=BLUE,
            add_vertex_dots=False
        )
        
        line2 = axes.plot_line_graph(
            range(len(data2)), data2,
            line_color=RED,
            add_vertex_dots=False
        )
        
        line3 = axes.plot_line_graph(
            range(len(data3)), data3,
            line_color=GREEN,
            add_vertex_dots=False
        )
        
        # Legend
        legend = VGroup(
            VGroup(Line(LEFT*0.3, RIGHT*0.3, color=BLUE), Text("Series 1", font_size=20)),
            VGroup(Line(LEFT*0.3, RIGHT*0.3, color=RED), Text("Series 2", font_size=20)),
            VGroup(Line(LEFT*0.3, RIGHT*0.3, color=GREEN), Text("Series 3", font_size=20))
        )
        
        for item in legend:
            item[1].next_to(item[0], RIGHT, buff=0.2)
            item.arrange(RIGHT)
        
        legend.arrange(DOWN, aligned_edge=LEFT)
        legend.to_corner(UR)
        
        title = Text("Multiple Data Series", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes), Write(axes_labels))
        self.play(Create(line1['line_graph']), run_time=1.5)
        self.play(Create(line2['line_graph']), run_time=1.5)
        self.play(Create(line3['line_graph']), run_time=1.5)
        self.play(Write(legend))
        self.wait(2)

class RealTimeDataAnimation(Scene):
    def construct(self):
        # Simulate real-time data stream
        axes = Axes(
            x_range=[0, 50, 10],
            y_range=[-3, 3, 1],
            x_length=10,
            y_length=5
        )
        axes_labels = axes.get_axis_labels(x_label="Time", y_label="Value")
        
        self.play(Create(axes), Write(axes_labels))
        
        # Start with empty data
        data_points = []
        
        # Points group
        points_group = VGroup()
        line = VMobject(color=BLUE)
        
        title = Text("Real-Time Data Stream", font_size=42)
        title.to_edge(UP)
        self.play(Write(title))
        
        # Simulate streaming
        for i in range(50):
            # Generate new data point
            value = np.sin(i * 0.2) + np.random.randn() * 0.3
            data_points.append(value)
            
            # Add point
            point = Dot(axes.c2p(i, value), radius=0.04, color=RED)
            points_group.add(point)
            
            # Update line
            if len(data_points) > 1:
                points_coords = [axes.c2p(j, val) for j, val in enumerate(data_points)]
                new_line = VMobject(color=BLUE)
                new_line.set_points_smoothly(points_coords)
                
                if i == 1:
                    self.add(new_line)
                    line = new_line
                else:
                    self.play(Transform(line, new_line), Create(point), run_time=0.1, rate_func=linear)
            else:
                self.play(Create(point), run_time=0.1)
        
        self.wait(2)
```

**Helper script for data preparation:**

**File: data_preparation.py**
```python
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

def prepare_stock_data():
    """Generate sample stock-like data"""
    dates = pd.date_range('2024-01-01', periods=252)  # Trading days
    
    # Random walk with drift
    returns = np.random.randn(252) * 0.02 + 0.0003
    prices = 100 * np.exp(np.cumsum(returns))
    
    df = pd.DataFrame({
        'date': dates,
        'price': prices,
        'volume': np.random.randint(1000000, 5000000, 252),
        'moving_avg_20': pd.Series(prices).rolling(20).mean(),
        'moving_avg_50': pd.Series(prices).rolling(50).mean()
    })
    
    df.to_csv('stock_data_for_manim.csv', index=False)
    return df

def prepare_scientific_data():
    """Generate sample scientific measurement data"""
    time = np.linspace(0, 10, 1000)
    signal = np.sin(2 * np.pi * 1.5 * time) + 0.5 * np.sin(2 * np.pi * 3 * time)
    noise = np.random.randn(1000) * 0.2
    measurement = signal + noise
    
    df = pd.DataFrame({
        'time': time,
        'signal': signal,
        'measurement': measurement
    })
    
    df.to_csv('scientific_data_for_manim.csv', index=False)
    return df

def create_summary_plots(df, filename_prefix):
    """Create summary plots using matplotlib"""
    fig, axes = plt.subplots(2, 2, figsize=(12, 10))
    
    # Time series
    axes[0, 0].plot(df.iloc[:, 1])
    axes[0, 0].set_title('Time Series')
    axes[0, 0].grid(True)
    
    # Histogram
    axes[0, 1].hist(df.iloc[:, 1], bins=50, edgecolor='black')
    axes[0, 1].set_title('Distribution')
    axes[0, 1].grid(True)
    
    # Autocorrelation (simple version)
    axes[1, 0].acorr(df.iloc[:, 1] - df.iloc[:, 1].mean(), maxlags=50)
    axes[1, 0].set_title('Autocorrelation')
    axes[1, 0].grid(True)
    
    # Statistics table
    stats = df.describe()
    axes[1, 1].axis('off')
    axes[1, 1].table(cellText=stats.values, 
                     rowLabels=stats.index,
                     colLabels=stats.columns,
                     loc='center')
    
    plt.tight_layout()
    plt.savefig(f'{filename_prefix}_summary.png', dpi=150, facecolor='white')
    plt.close()

if __name__ == "__main__":
    print("Preparing data for manim visualization...")
    
    # Stock data
    stock_df = prepare_stock_data()
    create_summary_plots(stock_df[['price']], 'stock')
    print("✓ Stock data prepared")
    
    # Scientific data
    sci_df = prepare_scientific_data()
    create_summary_plots(sci_df[['measurement']], 'scientific')
    print("✓ Scientific data prepared")
    
    print("\nData files created:")
    print("  - stock_data_for_manim.csv")
    print("  - scientific_data_for_manim.csv")
    print("  - stock_summary.png")
    print("  - scientific_summary.png")
```

---

## Exercise 9: Production Workflow - Complete Video Project

**Objective:** Create a complete educational video using all learned techniques.

### Task

**File: ex09_complete_project.py**
```python
from manim import *
import numpy as np

class CompleteVideoProject(Scene):
    """
    Complete educational video: "Understanding Linear Regression"
    Demonstrates full workflow with sections, data, equations, and visualizations
    """
    
    def construct(self):
        # Section 1: Title
        self.next_section("Title", skip_animations=False)
        self.show_title()
        
        # Section 2: Problem Setup
        self.next_section("ProblemSetup", skip_animations=False)
        self.show_problem()
        
        # Section 3: Data Visualization
        self.next_section("DataVisualization", skip_animations=False)
        self.show_data()
        
        # Section 4: Mathematical Derivation
        self.next_section("MathDerivation", skip_animations=False)
        self.show_math()
        
        # Section 5: Fitting Process
        self.next_section("FittingProcess", skip_animations=False)
        self.show_fitting()
        
        # Section 6: Conclusion
        self.next_section("Conclusion", skip_animations=False)
        self.show_conclusion()
    
    def show_title(self):
        """Title sequence"""
        title = Text("Understanding Linear Regression", font_size=56)
        title.set_color_by_gradient(BLUE, GREEN)
        
        subtitle = Text("A Visual Introduction", font_size=36)
        subtitle.next_to(title, DOWN, buff=0.5)
        
        self.play(Write(title), run_time=2)
        self.play(FadeIn(subtitle))
        self.wait(2)
        
        self.play(FadeOut(title), FadeOut(subtitle))
    
    def show_problem(self):
        """Explain the problem"""
        problem_text = Text("The Problem:", font_size=42)
        problem_text.to_edge(UP)
        
        description = Text(
            "Given data points, find the best-fitting line",
            font_size=32
        )
        description.next_to(problem_text, DOWN, buff=1)
        
        formula = MathTex(r"y = mx + b", font_size=60)
        formula.next_to(description, DOWN, buff=1)
        
        self.play(Write(problem_text))
        self.play(Write(description))
        self.play(Write(formula))
        self.wait(2)
        
        self.play(FadeOut(problem_text), FadeOut(description), FadeOut(formula))
    
    def show_data(self):
        """Show scattered data"""
        # Generate data
        np.random.seed(42)
        x_data = np.linspace(0, 5, 30)
        y_data = 2 * x_data + 1 + np.random.randn(30) * 0.8
        
        # Create axes
        axes = Axes(
            x_range=[0, 6, 1],
            y_range=[0, 12, 2],
            x_length=8,
            y_length=5
        )
        axes_labels = axes.get_axis_labels(x_label="x", y_label="y")
        
        # Plot points
        points = VGroup(*[
            Dot(axes.c2p(x, y), radius=0.06, color=BLUE)
            for x, y in zip(x_data, y_data)
        ])
        
        title = Text("Observed Data Points", font_size=38)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes), Write(axes_labels))
        self.play(LaggedStart(*[Create(pt) for pt in points], lag_ratio=0.05))
        self.wait(2)
        
        # Store for next section
        self.axes = axes
        self.points = points
        self.x_data = x_data
        self.y_data = y_data
        self.title_mob = title
    
    def show_math(self):
        """Explain mathematical derivation"""
        self.play(FadeOut(self.title_mob))
        
        math_title = Text("Finding the Best Fit", font_size=38)
        math_title.to_edge(UP)
        self.play(Write(math_title))
        
        # Minimize squared errors
        equations = VGroup(
            MathTex(r"\text{Minimize: } \sum_{i=1}^n (y_i - (mx_i + b))^2"),
            MathTex(r"\frac{\partial}{\partial m} = 0, \quad \frac{\partial}{\partial b} = 0"),
            MathTex(r"m = \frac{n\sum xy - \sum x \sum y}{n\sum x^2 - (\sum x)^2}"),
            MathTex(r"b = \frac{\sum y - m \sum x}{n}")
        )
        
        equations.arrange(DOWN, buff=0.6)
        equations.scale(0.8)
        equations.next_to(self.axes, RIGHT, buff=1)
        
        for eq in equations:
            self.play(Write(eq))
            self.wait(1.5)
        
        self.wait(2)
        self.play(FadeOut(equations), FadeOut(math_title))
    
    def show_fitting(self):
        """Animate the fitting process"""
        title = Text("Fitting the Line", font_size=38)
        title.to_edge(UP)
        self.play(Write(title))
        
        # Calculate actual regression line
        m = np.polyfit(self.x_data, self.y_data, 1)[0]
        b = np.polyfit(self.x_data, self.y_data, 1)[1]
        
        # Show different candidate lines
        m_tracker = ValueTracker(0)
        b_tracker = ValueTracker(5)
        
        line = always_redraw(lambda: self.axes.plot(
            lambda x: m_tracker.get_value() * x + b_tracker.get_value(),
            color=RED,
            x_range=[0, 5]
        ))
        
        equation_label = always_redraw(lambda: MathTex(
            f"y = {m_tracker.get_value():.2f}x + {b_tracker.get_value():.2f}",
            font_size=32,
            color=RED
        ).to_corner(UR))
        
        # Error lines
        error_lines = always_redraw(lambda: VGroup(*[
            Line(
                self.axes.c2p(x, y),
                self.axes.c2p(x, m_tracker.get_value() * x + b_tracker.get_value()),
                color=YELLOW,
                stroke_width=2
            )
            for x, y in zip(self.x_data, self.y_data)
        ]))
        
        self.add(line, equation_label, error_lines)
        
        # Animate to best fit
        self.play(
            m_tracker.animate.set_value(m),
            b_tracker.animate.set_value(b),
            run_time=4,
            rate_func=smooth
        )
        
        self.wait(2)
        
        # Remove error lines
        self.play(FadeOut(error_lines))
        self.wait()
        
        self.final_line = line
        self.equation_label = equation_label
    
    def show_conclusion(self):
        """Conclusion"""
        conclusion_text = Text("Linear Regression Complete!", font_size=48)
        conclusion_text.set_color_by_gradient(BLUE, GREEN)
        
        self.play(FadeOut(self.axes), FadeOut(self.points))
        self.play(self.final_line.animate.move_to(ORIGIN).scale(2))
        self.play(self.equation_label.animate.next_to(self.final_line, DOWN, buff=1).scale(1.5))
        
        self.play(Write(conclusion_text.to_edge(UP)))
        self.wait(3)
        
        self.play(*[FadeOut(mob) for mob in self.mobjects])
```

**Render complete project:**
```bash
# Render specific sections during development
manim -pql --section_names "DataVisualization,FittingProcess" ex09_complete_project.py CompleteVideoProject

# Final render all sections in high quality
manim -pqh ex09_complete_project.py CompleteVideoProject

# 4K production render
manim -pqk ex09_complete_project.py CompleteVideoProject
```

---

## Exercise 10: Advanced - Custom Manim Scene with Real Project Data

**Objective:** Create your own visualization project integrating everything learned.

### Project Ideas

1. **Stock Market Analysis**
   - Load historical stock data
   - Animated candlestick charts
   - Moving averages and indicators
   - Volume visualization

2. **Machine Learning Visualization**
   - Neural network architecture
   - Backpropagation animation
   - Decision boundaries
   - Loss function convergence

3. **Physics Simulation**
   - Projectile motion
   - Pendulum dynamics
   - Wave interference
   - Orbital mechanics

4. **Mathematical Concepts**
   - Fourier transforms
   - Taylor series approximation
   - Complex number operations
   - Matrix transformations

### Template

**File: ex10_custom_project.py**
```python
from manim import *
import numpy as np
import pandas as pd

class YourCustomProject(Scene):
    """
    TODO: Describe your project
    """
    
    def construct(self):
        # Section 1: Introduction
        self.next_section("Introduction")
        self.introduce_topic()
        
        # Section 2: Data Loading
        self.next_section("DataLoading")
        self.load_and_prepare_data()
        
        # Section 3: Main Visualization
        self.next_section("MainVisualization")
        self.create_main_visualization()
        
        # Section 4: Insights
        self.next_section("Insights")
        self.show_insights()
        
        # Section 5: Conclusion
        self.next_section("Conclusion")
        self.conclude()
    
    def introduce_topic(self):
        """Introduce your topic"""
        title = Text("Your Project Title", font_size=56)
        self.play(Write(title))
        self.wait(2)
        self.play(FadeOut(title))
    
    def load_and_prepare_data(self):
        """Load your data"""
        # TODO: Load your CSV/numpy data
        self.data = np.random.randn(100)
    
    def create_main_visualization(self):
        """Main visualization"""
        axes = Axes()
        self.play(Create(axes))
        # TODO: Your visualization
        self.wait(2)
    
    def show_insights(self):
        """Show key insights"""
        insight_text = Text("Key Insight", font_size=42)
        self.play(Write(insight_text))
        self.wait(2)
    
    def conclude(self):
        """Conclusion"""
        conclusion = Text("Thank you!", font_size=48)
        self.play(Write(conclusion))
        self.wait(2)
```

---

## Summary

You've completed comprehensive manim training covering:

✅ **Installation** - x86_64 and ARM macOS setup
✅ **Basic Scenes** - Shapes, transformations, colors
✅ **Mathematical Equations** - LaTeX rendering, derivations
✅ **Function Plots** - Graphing, derivatives, integrals
✅ **Data Visualization** - CSV, NumPy, real data
✅ **Sections** - Partial rendering workflow
✅ **Custom Animations** - Updaters, custom classes
✅ **3D Scenes** - Camera movements, surfaces
✅ **Data Integration** - External data to manim pipeline
✅ **Production Workflow** - Complete video projects

**Key Commands:**
```bash
# Quality flags
manim -pql  # Low quality preview
manim -pqh  # High quality
manim -pqk  # 4K quality

# Sections
manim --section_names "Section1,Section2"
manim --skip_sections "Intro"

# Save last frame
manim -s -ql scene.py MyScene

# List scenes
manim scene.py --list_scenes
```

**Next Steps:**
- Create educational content for your field
- Contribute to manim community edition
- Explore advanced 3D animations
- Build interactive presentations
- Integrate with other visualization tools

**Resources:**
- [Manim Community Docs](https://docs.manim.community/)
- [3Blue1Brown's channel](https://www.youtube.com/c/3blue1brown)
- [Manim GitHub](https://github.com/ManimCommunity/manim)
- [Example Gallery](https://docs.manim.community/en/stable/examples.html)
