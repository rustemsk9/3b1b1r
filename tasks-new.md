# Manim Learning Tasks - SSH/Remote Workflow Edition

## Overview
This guide contains manim learning tasks adapted for working remotely via SSH from your MacBook Pro to a Docker container running on your iMac. All commands assume you're connected via SSH to the container.

**Setup Requirements:**
- Docker container running on iMac with SSH enabled
- SSH connection from MacBook Pro: `ssh -p 2727 manimuser@<IMAC_IP>`
- Volume mount: `/Users/rsatimov/Downloads/mnm` → `/home/manimuser/manim`
- Files automatically sync between iMac and container

**Quick Start:**
1. SSH into container: `ssh -p 2727 manimuser@<IMAC_IP>`
2. Navigate to workspace: `cd /home/manimuser/manim` (default location)
3. Create/edit Python files: `nano filename.py` or `vim filename.py`
4. Render animations: `manim -pql filename.py SceneName`
5. Videos saved to: `media/videos/filename/<quality>/SceneName.mp4`
6. Access files from iMac: `/Users/rsatimov/Downloads/mnm/media/...`

---

## SSH Workflow Basics

### Connecting and File Management
```bash
# From MacBook Pro - Connect to container
ssh -p 2727 manimuser@<IMAC_IP>

# Once connected - check current directory
pwd
# Output: /home/manimuser/manim

# List files
ls -la

# Create new Python file
nano ex01_shapes.py
# OR
vim ex01_shapes.py

# Edit existing file
nano parts.py

# View file contents
cat start.py

# Copy file within container
cp start.py start_backup.py

# Remove file
rm unwanted_file.py
```

### Rendering Animations via SSH
```bash
# Render with preview flag (generates video, no preview in SSH)
manim -pql start.py HelloWorld

# Quality options:
manim -ql start.py HelloWorld   # Low quality (480p15)
manim -qm start.py HelloWorld   # Medium quality (720p30)
manim -qh start.py HelloWorld   # High quality (1080p60)
manim -qk start.py HelloWorld   # 4K quality (2160p60)

# Render specific scene
manim -pqh parts.py MyProject

# Render all scenes in file
manim -pqh parts.py

# Save last frame as image
manim -sqh parts.py MyProject
```

### Checking Generated Files
```bash
# List generated videos
ls -la media/videos/parts/1080p60/

# Check file size
du -h media/videos/parts/1080p60/MyProject.mp4

# View directory tree
tree media/videos/ -L 3

# Find all MP4 files
find media/ -name "*.mp4"

# Check disk usage
df -h
```

### Transferring Files (from MacBook Pro)
```bash
# Download single video
scp -P 2727 manimuser@<IMAC_IP>:/home/manimuser/manim/media/videos/parts/1080p60/MyProject.mp4 ~/Downloads/

# Download all videos from a scene
scp -P 2727 -r manimuser@<IMAC_IP>:/home/manimuser/manim/media/videos/parts ~/Downloads/

# Upload Python file to container
scp -P 2727 ~/Desktop/new_animation.py manimuser@<IMAC_IP>:/home/manimuser/manim/

# Use SFTP for interactive file transfer
sftp -P 2727 manimuser@<IMAC_IP>
# Then use: get, put, ls, lcd, cd commands
```

---

## Exercise 0: Installation Verification

**Objective:** Verify manim is working correctly in the container.

### Task: Test Installation

**SSH Command:**
```bash
ssh -p 2727 manimuser@<IMAC_IP>
cd /home/manimuser/manim
```

**Check versions:**
```bash
manim --version
python --version
which manim
python -c "import manim; print(manim.__version__)"
```

**Test existing scenes:**
```bash
# Test HelloWorld scene
manim -pql start.py HelloWorld

# Check output
ls -la media/videos/start/480p15/HelloWorld.mp4

# Test multi-section scene
manim -pql parts.py MyProject
ls -la media/videos/parts/480p15/
```

**Expected Output:**
- Videos generated in `media/videos/` directory
- No errors during rendering
- MP4 files accessible

---

## Exercise 1: Basic Shapes and Transformations

**Objective:** Create your first manim animations with basic shapes.

### Task 1.1: Simple Shapes

**Create file via SSH:**
```bash
ssh -p 2727 manimuser@<IMAC_IP>
cd /home/manimuser/manim
nano ex01_shapes.py
```

**File: ex01_shapes.py**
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
        new_square = Square(side_length=2, color=BLUE).shift(LEFT * 3)
        self.play(Transform(circle, new_square))
        self.wait()
        
        # Rotate and scale
        self.play(
            Rotate(square, PI/4),
            triangle.animate.scale(1.5),
            run_time=1.5
        )
        self.wait()
        
        # Fade out
        self.play(
            FadeOut(circle),
            FadeOut(square),
            FadeOut(triangle)
        )
```

**Render:**
```bash
manim -pql ex01_shapes.py BasicShapes
manim -pqh ex01_shapes.py BasicShapes  # High quality
```

**Verify output:**
```bash
ls -la media/videos/ex01_shapes/480p15/
ls -la media/videos/ex01_shapes/1080p60/
```

### Task 1.2: Shape Morphing

**Add to ex01_shapes.py:**
```python
class ShapeMorphing(Scene):
    def construct(self):
        # Create initial shape
        shapes = [
            Circle(radius=1, color=BLUE),
            Square(side_length=2, color=RED),
            Triangle(color=GREEN),
            Star(color=YELLOW),
            RegularPolygon(n=6, color=PURPLE)
        ]
        
        current_shape = shapes[0]
        self.play(Create(current_shape))
        self.wait(0.5)
        
        # Morph through shapes
        for shape in shapes[1:]:
            self.play(Transform(current_shape, shape), run_time=1)
            self.wait(0.5)
        
        self.wait()
```

**Render:**
```bash
manim -pqh ex01_shapes.py ShapeMorphing
```

---

## Exercise 2: Text and Mathematical Equations

**Objective:** Render text and LaTeX mathematical equations.

### Task 2.1: Text Animations

**Create file:**
```bash
nano ex02_text.py
```

**File: ex02_text.py**
```python
from manim import *

class TextAnimations(Scene):
    def construct(self):
        # Simple text
        text = Text("Hello from Docker!", font_size=48)
        self.play(Write(text))
        self.wait()
        
        # Transform text
        new_text = Text("Manim is awesome!", font_size=48, color=BLUE)
        self.play(Transform(text, new_text))
        self.wait()
        
        # Move and scale
        self.play(
            text.animate.scale(0.5).to_edge(UP)
        )
        self.wait()
        
        # Multiple text objects
        text2 = Text("SSH Connection", font_size=36, color=GREEN)
        text3 = Text("Working Great!", font_size=36, color=RED)
        
        text2.next_to(text, DOWN, buff=1)
        text3.next_to(text2, DOWN, buff=0.5)
        
        self.play(Write(text2))
        self.play(Write(text3))
        self.wait(2)

class ColorfulText(Scene):
    def construct(self):
        text = Text("Rainbow Colors")
        text.set_color_by_gradient(RED, ORANGE, YELLOW, GREEN, BLUE, PURPLE)
        
        self.play(Write(text))
        self.wait()
        
        self.play(text.animate.scale(1.5))
        self.play(Rotate(text, PI))
        self.wait()
```

**Render:**
```bash
manim -pqh ex02_text.py TextAnimations
manim -pqh ex02_text.py ColorfulText
```

### Task 2.2: Mathematical Equations

**Add to ex02_text.py:**
```python
class MathEquations(Scene):
    def construct(self):
        # Title
        title = Text("Mathematical Beauty", font_size=42)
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
            font_size=60,
            color=GOLD
        )
        
        self.play(Transform(pythagoras, euler))
        self.wait(2)

class QuadraticFormula(Scene):
    def construct(self):
        # Build equation step by step
        eq1 = MathTex(r"ax^2 + bx + c = 0")
        self.play(Write(eq1))
        self.wait()
        
        # Solve for x
        eq2 = MathTex(r"x^2 + \frac{b}{a}x + \frac{c}{a} = 0")
        self.play(Transform(eq1, eq2))
        self.wait()
        
        # Final formula
        final = MathTex(
            r"x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}",
            font_size=72
        )
        final.set_color_by_gradient(BLUE, GREEN)
        
        self.play(Transform(eq1, final))
        self.wait()
        
        # Box around formula
        box = SurroundingRectangle(eq1, color=YELLOW, buff=0.3)
        self.play(Create(box))
        self.wait(2)
```

**Render:**
```bash
manim -pqh ex02_text.py MathEquations
manim -pqh ex02_text.py QuadraticFormula
```

---

## Exercise 3: Graphs and Functions

**Objective:** Plot mathematical functions and create graphs.

### Task 3.1: Simple Function Plot

**Create file:**
```bash
nano ex03_graphs.py
```

**File: ex03_graphs.py**
```python
from manim import *

class SimpleFunctionPlot(Scene):
    def construct(self):
        # Create axes
        axes = Axes(
            x_range=[-3, 3, 1],
            y_range=[-5, 5, 1],
            x_length=8,
            y_length=6,
            axis_config={"color": BLUE},
        )
        
        # Create labels
        labels = axes.get_axis_labels(x_label="x", y_label="y")
        
        # Plot function
        graph = axes.plot(lambda x: x**2, color=GREEN)
        graph_label = axes.get_graph_label(graph, label="y=x^2")
        
        # Animate
        self.play(Create(axes), Write(labels))
        self.wait()
        self.play(Create(graph))
        self.play(Write(graph_label))
        self.wait(2)

class MultipleFunctions(Scene):
    def construct(self):
        axes = Axes(
            x_range=[-5, 5, 1],
            y_range=[-3, 3, 1],
            axis_config={"color": GREY},
        )
        
        labels = axes.get_axis_labels()
        
        # Multiple functions
        graphs = VGroup(
            axes.plot(lambda x: x, color=RED),
            axes.plot(lambda x: x**2, color=GREEN),
            axes.plot(lambda x: x**3, color=BLUE),
        )
        
        # Labels
        graph_labels = VGroup(
            axes.get_graph_label(graphs[0], label="y=x"),
            axes.get_graph_label(graphs[1], label="y=x^2"),
            axes.get_graph_label(graphs[2], label="y=x^3"),
        )
        
        self.play(Create(axes), Write(labels))
        self.wait()
        
        # Draw graphs one by one
        for graph, label in zip(graphs, graph_labels):
            self.play(Create(graph), run_time=1)
            self.play(Write(label))
            self.wait(0.5)
        
        self.wait(2)

class SineCosine(Scene):
    def construct(self):
        axes = Axes(
            x_range=[0, 2*PI, PI/2],
            y_range=[-1.5, 1.5, 0.5],
            x_length=10,
            y_length=6,
            tips=False,
        )
        
        # Custom x-axis labels
        x_labels = VGroup()
        for x_val in [0, PI/2, PI, 3*PI/2, 2*PI]:
            label_tex = {
                0: "0",
                PI/2: r"\frac{\pi}{2}",
                PI: r"\pi",
                3*PI/2: r"\frac{3\pi}{2}",
                2*PI: r"2\pi"
            }[x_val]
            label = MathTex(label_tex, font_size=24)
            label.next_to(axes.c2p(x_val, 0), DOWN)
            x_labels.add(label)
        
        y_label = axes.get_y_axis_label("y")
        
        # Plot sine and cosine
        sine = axes.plot(lambda x: np.sin(x), color=BLUE)
        cosine = axes.plot(lambda x: np.cos(x), color=RED)
        
        sine_label = axes.get_graph_label(sine, label=r"\sin(x)", x_val=PI/2, direction=UP)
        cosine_label = axes.get_graph_label(cosine, label=r"\cos(x)", x_val=PI, direction=UP)
        
        # Animate
        self.play(Create(axes), Write(x_labels), Write(y_label))
        self.wait()
        
        self.play(Create(sine), Write(sine_label))
        self.wait()
        
        self.play(Create(cosine), Write(cosine_label))
        self.wait(2)
```

**Render:**
```bash
manim -pqh ex03_graphs.py SimpleFunctionPlot
manim -pqh ex03_graphs.py MultipleFunctions
manim -pqh ex03_graphs.py SineCosine
```

**Check outputs:**
```bash
ls -la media/videos/ex03_graphs/1080p60/
```

---

## Exercise 4: Partial Rendering with Sections

**Objective:** Use sections to render only parts of your animation efficiently.

### Task 4.1: Multi-Section Animation

**Create file:**
```bash
nano ex04_sections.py
```

**File: ex04_sections.py**
```python
from manim import *

class MultiPartAnimation(Scene):
    def construct(self):
        # === SECTION 1: Introduction ===
        self.next_section("intro", skip_animations=False)
        
        title = Text("Multi-Section Animation", font_size=48)
        subtitle = Text("Efficient Partial Rendering", font_size=32, color=GRAY)
        subtitle.next_to(title, DOWN)
        
        self.play(Write(title))
        self.play(FadeIn(subtitle))
        self.wait()
        self.play(FadeOut(title), FadeOut(subtitle))
        
        # === SECTION 2: Shapes ===
        self.next_section("shapes", skip_animations=False)
        
        shapes = VGroup(
            Circle(color=RED, radius=0.5),
            Square(color=GREEN, side_length=1),
            Triangle(color=BLUE)
        ).arrange(RIGHT, buff=1)
        
        self.play(LaggedStart(*[Create(s) for s in shapes], lag_ratio=0.3))
        self.wait()
        
        self.play(
            shapes.animate.arrange(DOWN, buff=0.5)
        )
        self.wait()
        self.play(FadeOut(shapes))
        
        # === SECTION 3: Math ===
        self.next_section("math", skip_animations=False)
        
        equation = MathTex(
            r"\int_{a}^{b} f(x) \, dx = F(b) - F(a)",
            font_size=60
        )
        
        self.play(Write(equation))
        self.wait()
        
        box = SurroundingRectangle(equation, color=YELLOW)
        self.play(Create(box))
        self.wait()
        
        self.play(FadeOut(equation), FadeOut(box))
        
        # === SECTION 4: Finale ===
        self.next_section("finale", skip_animations=False)
        
        finale_text = Text("The End", font_size=72, color=GOLD)
        self.play(Write(finale_text))
        self.play(finale_text.animate.scale(1.5))
        self.wait(2)
```

**Render all sections:**
```bash
manim -pqh ex04_sections.py MultiPartAnimation
```

**Render specific section:**
```bash
# Only render the "math" section
manim -pqh ex04_sections.py MultiPartAnimation --section_name math

# Render from "shapes" section onwards
manim -pqh ex04_sections.py MultiPartAnimation --from_section_name shapes
```

**Check partial renders:**
```bash
ls -la media/videos/ex04_sections/1080p60/partial_movie_files/MultiPartAnimation/
```

---

## Exercise 5: Working with Data (Scipy/Pandas)

**Objective:** Integrate data visualization with manim using scipy and pandas.

### Task 5.1: Bar Chart Animation

**Create file:**
```bash
nano ex05_data.py
```

**File: ex05_data.py**
```python
from manim import *
import numpy as np

class BarChartAnimation(Scene):
    def construct(self):
        # Create data
        data = [3, 8, 5, 10, 7, 6]
        labels = ["A", "B", "C", "D", "E", "F"]
        
        # Create bar chart
        chart = BarChart(
            values=data,
            bar_names=labels,
            y_range=[0, 12, 2],
            x_length=10,
            y_length=6,
            bar_colors=[RED, GREEN, BLUE, YELLOW, PURPLE, ORANGE]
        )
        
        title = Text("Bar Chart Example", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(chart))
        self.wait()
        
        # Animate bars growing
        self.play(chart.animate.change_bar_values([5, 10, 7, 12, 9, 8]))
        self.wait(2)

class DataDistribution(Scene):
    def construct(self):
        # Generate normal distribution data
        from scipy import stats
        
        axes = Axes(
            x_range=[-4, 4, 1],
            y_range=[0, 0.5, 0.1],
            x_length=10,
            y_length=6,
            tips=False
        )
        
        labels = axes.get_axis_labels(x_label="x", y_label="P(x)")
        
        # Plot normal distribution
        normal_curve = axes.plot(
            lambda x: stats.norm.pdf(x, 0, 1),
            color=BLUE
        )
        
        title = Text("Normal Distribution", font_size=42)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(axes), Write(labels))
        self.play(Create(normal_curve))
        self.wait(2)

class DataComparison(Scene):
    def construct(self):
        import pandas as pd
        
        # Simulate data
        data = {
            'Month': ['Jan', 'Feb', 'Mar', 'Apr', 'May'],
            'Sales': [100, 150, 120, 200, 180]
        }
        
        # Create visualization
        chart = BarChart(
            values=data['Sales'],
            bar_names=data['Month'],
            y_range=[0, 250, 50],
            x_length=8,
            y_length=5,
            bar_colors=[BLUE] * 5
        )
        
        title = Text("Monthly Sales", font_size=36)
        title.to_edge(UP)
        
        self.play(Write(title))
        self.play(Create(chart))
        self.wait()
        
        # Highlight maximum
        max_idx = data['Sales'].index(max(data['Sales']))
        self.play(chart.bars[max_idx].animate.set_color(GREEN))
        self.wait(2)
```

**Render:**
```bash
manim -pqh ex05_data.py BarChartAnimation
manim -pqh ex05_data.py DataDistribution
manim -pqh ex05_data.py DataComparison
```

---

## Exercise 6: Advanced Animations

**Objective:** Create complex animations with multiple objects and timing.

### Task 6.1: Coordinate Transformation

**Create file:**
```bash
nano ex06_advanced.py
```

**File: ex06_advanced.py**
```python
from manim import *

class CoordinateTransform(Scene):
    def construct(self):
        # Create coordinate plane
        plane = NumberPlane(
            x_range=[-5, 5, 1],
            y_range=[-5, 5, 1],
            background_line_style={"stroke_opacity": 0.3}
        )
        
        self.play(Create(plane))
        self.wait()
        
        # Create points
        points = VGroup(*[
            Dot(plane.c2p(x, x**2 * 0.5), color=RED)
            for x in np.linspace(-3, 3, 20)
        ])
        
        # Create curve
        curve = plane.plot(lambda x: x**2 * 0.5, color=BLUE)
        
        self.play(LaggedStart(*[GrowFromCenter(p) for p in points], lag_ratio=0.1))
        self.wait()
        
        self.play(Create(curve))
        self.wait()
        
        # Transform
        self.play(
            plane.animate.scale(0.7),
            curve.animate.set_color(GREEN),
            points.animate.set_color(YELLOW)
        )
        self.wait(2)

class VectorAnimation(Scene):
    def construct(self):
        plane = NumberPlane()
        self.add(plane)
        
        # Create vectors
        v1 = Arrow(ORIGIN, [2, 1, 0], buff=0, color=RED)
        v2 = Arrow(ORIGIN, [1, 2, 0], buff=0, color=BLUE)
        
        v1_label = MathTex(r"\vec{v}_1", color=RED).next_to(v1, RIGHT)
        v2_label = MathTex(r"\vec{v}_2", color=BLUE).next_to(v2, LEFT)
        
        self.play(GrowArrow(v1), Write(v1_label))
        self.wait()
        self.play(GrowArrow(v2), Write(v2_label))
        self.wait()
        
        # Vector addition
        v_sum = Arrow(ORIGIN, [3, 3, 0], buff=0, color=GREEN)
        v_sum_label = MathTex(r"\vec{v}_1 + \vec{v}_2", color=GREEN).next_to(v_sum, UR)
        
        self.play(
            Transform(VGroup(v1.copy(), v2.copy()), v_sum),
            Write(v_sum_label)
        )
        self.wait(2)

class ComplexAnimation(Scene):
    def construct(self):
        # Title
        title = Text("Complex Animation Demo", font_size=48)
        self.play(Write(title))
        self.play(title.animate.scale(0.5).to_edge(UP))
        
        # Create grid of objects
        grid = VGroup()
        for i in range(5):
            row = VGroup()
            for j in range(5):
                square = Square(side_length=0.5, color=BLUE, fill_opacity=0.5)
                square.move_to([j - 2, 2 - i, 0])
                row.add(square)
            grid.add(row)
        
        # Animate grid
        self.play(LaggedStart(
            *[Create(square) for row in grid for square in row],
            lag_ratio=0.02
        ))
        self.wait()
        
        # Wave effect
        for i in range(5):
            for j in range(5):
                delay = (i + j) * 0.1
                self.play(
                    grid[i][j].animate.set_color(RED).scale(1.2),
                    run_time=0.2
                )
        
        self.wait()
        
        # Collapse
        self.play(
            grid.animate.scale(0).move_to(ORIGIN),
            run_time=2
        )
        self.wait()
```

**Render:**
```bash
manim -pqh ex06_advanced.py CoordinateTransform
manim -pqh ex06_advanced.py VectorAnimation
manim -pqh ex06_advanced.py ComplexAnimation
```

---

## Workflow Tips and Best Practices

### Efficient SSH Workflow

1. **Use screen or tmux for persistent sessions:**
```bash
ssh -p 2727 manimuser@<IMAC_IP>

# Start screen session
screen -S manim_work

# Detach: Ctrl+A, then D
# Reattach: screen -r manim_work
```

2. **Create aliases on MacBook for quick access:**
```bash
# Add to ~/.bashrc or ~/.zshrc on MacBook
alias manim-ssh='ssh -p 2727 manimuser@<IMAC_IP>'
alias manim-sftp='sftp -P 2727 manimuser@<IMAC_IP>'

# Then simply use:
manim-ssh
```

3. **Batch rendering multiple scenes:**
```bash
# Render all scenes in a file
for scene in BasicShapes ShapeMorphing; do
    manim -pqh ex01_shapes.py $scene
done

# Render multiple files
for file in ex01_shapes.py ex02_text.py ex03_graphs.py; do
    manim -pqh $file
done
```

4. **Monitor rendering progress:**
```bash
# Watch file size grow
watch -n 1 ls -lh media/videos/ex03_graphs/1080p60/

# Check system resources
htop
# or
top
```

5. **Organize your work:**
```bash
# Create subdirectories for exercises
mkdir -p exercises/{basics,intermediate,advanced}

# Move files
mv ex01_*.py exercises/basics/
mv ex02_*.py exercises/basics/
mv ex06_*.py exercises/advanced/

# Render from subdirectory
cd exercises/basics
manim -pqh ex01_shapes.py BasicShapes
```

### Debugging Tips

**Check manim configuration:**
```bash
manim cfg show
```

**Test with simple scene first:**
```bash
nano test.py
```

```python
from manim import *

class Test(Scene):
    def construct(self):
        self.add(Text("Test"))
```

```bash
manim -ql test.py Test
```

**View error logs:**
```bash
# Check recent logs
ls -lt media/videos/*/  | head

# Search for errors in output
manim -pql broken_scene.py 2>&1 | grep -i error
```

### Performance Optimization

**For faster iteration:**
```bash
# Use lowest quality during development
manim -ql scene.py Scene

# Skip to specific timestamp
manim -ql scene.py Scene --from_animation_number 5

# Render last frame only
manim -sql scene.py Scene
```

**Clean up cache:**
```bash
# Remove media files
rm -rf media/*

# Clean __pycache__
find . -type d -name "__pycache__" -exec rm -r {} +
```

---

## Quick Reference

### Common Commands
```bash
# Connect to container
ssh -p 2727 manimuser@<IMAC_IP>

# Render commands
manim -pql file.py Scene    # Low quality preview
manim -pqh file.py Scene    # High quality preview
manim -sqh file.py Scene    # Save last frame (image)

# File operations
ls -la                       # List files
nano file.py                 # Edit file
cat file.py                  # View file
cp file.py backup.py         # Copy file
rm file.py                   # Delete file

# Check outputs
ls -la media/videos/file/1080p60/
du -h media/                 # Check disk usage
find media/ -name "*.mp4"    # Find all videos

# Transfer files (from MacBook)
scp -P 2727 manimuser@<IMAC_IP>:/path/to/file.mp4 ~/Downloads/
```

### Quality Flags
- `-ql`: 480p 15fps (fast, for testing)
- `-qm`: 720p 30fps (medium)
- `-qh`: 1080p 60fps (high, recommended)
- `-qk`: 2160p 60fps (4K, slow)
- `-p`: Include preview flag
- `-s`: Save last frame as image

### Next Steps
1. Complete all exercises in order
2. Experiment with combining techniques
3. Create your own mathematical visualizations
4. Explore manim documentation: https://docs.manim.community/
5. Check 3Blue1Brown videos for inspiration

---

## Troubleshooting

**Cannot connect via SSH:**
- Check container is running: `docker ps` (on iMac)
- Verify iMac IP: `ipconfig getifaddr en0` (on iMac)
- Test port: `nc -zv <IMAC_IP> 2727` (from MacBook)

**Permission denied:**
- Check file ownership: `ls -la`
- Fix permissions: `sudo chown -R manimuser:manimuser /home/manimuser/manim`

**Rendering fails:**
- Check manim version: `manim --version`
- Test simple scene first
- Check logs for specific errors

**Files not syncing:**
- Verify volume mount: `docker inspect manim-server | grep Mounts` (on iMac)
- Check both paths exist and are accessible

**Out of disk space:**
- Check usage: `df -h`
- Clean media: `rm -rf media/videos/`
- Clean cache: `rm -rf __pycache__/`
