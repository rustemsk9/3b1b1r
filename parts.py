from manim import *


class MyProject(Scene):
    def construct(self):
        # --- Part 1 ---
        text = Text("This is Part 1")
        self.play(Write(text))
        self.wait()

        self.next_section("Transition to Part 2 ok")  # <--- This creates a "checkpoint"

        # --- Part 2 ---
        self.clear()  # Clear the scene for the next part
        text = Text("This is Part 2")
        self.play(Write(text))
        circle = Circle()
        self.play(Create(circle))
        self.wait()
        # --- Part 2 ---
        self.clear()  # Clear the scene for the next part
        text = Text("This is Part 3")
        self.play(Write(text))
        circle = Circle()
        self.play(Create(circle))
        self.wait()
        # --- Part 2 ---
        self.clear()  # Clear the scene for the next part
        text = Text("This is Part 4")
        self.play(Write(text))
        circle = Circle()
        self.play(Create(circle))
        self.wait()
