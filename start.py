from manim import *
# hey
class HelloWorld(Scene):
    def construct(self):
        text = Text("Hello M4 Mac!")
        # add the mobject directly instead of animating it
        self.add(text)
        self.wait(1)


if __name__ == "__main__":
    scene = HelloWorld()
    # render the scene to a file (saved in manim's media directory)
    scene.render()
