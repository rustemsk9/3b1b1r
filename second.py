from manim import *


class AbstractDerivative(Scene):
    def construct(self):
        # 1. Setup the Coordinates and Function
        axes = Axes(
            x_range=[-3, 3, 1],
            y_range=[-2, 2, 1],
            x_length=7,
            y_length=5,
            axis_config={"include_numbers": True},
        ).to_edge(LEFT, buff=0.5)

        # The function: f(x) = sin(x)
        def func(x):
            return np.sin(x)

        graph = axes.plot(func, color=BLUE)
        self.add(axes, graph)

        # 2. Control Variable (ValueTracker)
        # This tracks the x-coordinate where the derivative will be shown
        # x_val = ValueTracker(-2.5)
        x_val = ValueTracker(0.01)  # Instead of ValueTracker(0)
        # 3. Mobject for the Point
        input_point = Dot().add_updater(
            lambda m: m.move_to(
                axes.coords_to_point(x_val.get_value(), func(x_val.get_value()))
            )
        )

        # 4. Mobject for the Tangent Line
        # The TangentLine class is a clean abstraction for the derivative concept.
        # It takes the graph, the x_value, and the length of the line.
        tangent_line = TangentLine(
            graph, x_val.get_value(), length=3, color=YELLOW
        ).add_updater(
            # The line needs an updater to follow the ValueTracker's position
            lambda m: m.become(
                TangentLine(graph, x_val.get_value(), length=3, color=YELLOW)
            )
        )

        self.add(input_point, tangent_line)

        # 5. The Animation
        # Animate the x_val ValueTracker, which automatically updates the point and line
        # self.play(x_val.animate.set_value(2.5), run_time=5, rate_func=linear)

        self.wait(1)


if __name__ == "__main__":
    scene = AbstractDerivative()
    scene.render()
