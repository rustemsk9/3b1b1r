from manim_imports_ext import *


class TestCheckpoint(InteractiveScene):
    """
    Test scene for checkpoint_paste() workflow.
    
    Usage:
    1. Run: manimgl test_checkpoint.py TestCheckpoint -se 15
    2. Copy code snippets below and use checkpoint_paste() in IPython
    """
    
    def construct(self):
        # Title
        title = Text("Checkpoint Test Scene", font_size=48)
        title.to_edge(UP)
        self.add(title)
        
        # This is where we'll enter interactive mode
        # Place cursor here and run interactive task
        
        # Use checkpoint_paste() with code like:
        """
        # Test 1: Create a circle
        circle = Circle(radius=1)
        circle.set_color(BLUE)
        self.play(ShowCreation(circle))
        self.wait()
        self.play(title.animate.become(Text("Checkpoint Test Scene - Circle Created", font_size=48).to_edge(UP)))
        """
        
        # Or try:
        """
        # Test 2: Add text
        text = Text("Hello from checkpoint 3!", font_size=36)
        text.next_to(title, DOWN, buff=0.5)
        self.play(Write(text))
        # self.wait()
        """
        
        # Final message
        self.wait(2)
        self.renderer.save_frame()

        """
        # Test 3: Add text
        text = Text("Hello from checkpoint 4!", font_size=36)
        text.next_to(title, DOWN, buff=0.5)
        self.play(Write(text))
        # self.wait()
        """

class SimpleRender(InteractiveScene):
    """
    Simple scene that renders without interaction.
    
    Usage: manimgl test_checkpoint.py SimpleRender -w
    """
    
    def construct(self):
        # Create a circle
        circle = Circle(radius=2)
        circle.set_color(BLUE)
        
        # Create text
        text = Text("3Blue1Brown Manim", font_size=48)
        
        # Animate
        self.play(ShowCreation(circle))
        self.play(Write(text))
        self.wait()
        
        # Transform
        square = Square(side_length=4)
        square.set_color(RED)
        
        self.play(
            Transform(circle, square),
            text.animate.scale(0.5).to_edge(UP)
        )
        self.wait(2)


class InteractiveDemo(InteractiveScene):
    """
    Demo showing self.embed() usage.
    
    Usage: manimgl test_checkpoint.py InteractiveDemo
    """
    
    def construct(self):
        # Setup
        title = Text("Interactive Demo", font_size=48)
        title.to_edge(UP)
        self.play(Write(title))
        
        # First part runs automatically
        circle = Circle(radius=1.5)
        circle.set_color(BLUE)
        self.play(ShowCreation(circle))
        
        # Drop into interactive mode here
        self.embed()
        
        # This runs after you exit() from embed
        # Or you can run it manually with checkpoint_paste()
        square = Square(side_length=3)
        square.set_color(RED)
        self.play(Transform(circle, square))
        self.wait()


class QuickTest(InteractiveScene):
    """
    Quick test - no animation, just for testing imports.
    """
    
    def construct(self):
        text = Text("Setup works!", font_size=72)
        self.add(text)
        self.wait()
