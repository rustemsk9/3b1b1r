### First, if we need to save the image to a tar file with modifications.
```sh
docker build -t my-manim-plus .
```

### Save
```sh
docker save -o ~/Downloads/manim_image_tar manimcommunity/manim
```
### or to keep saving modifications?
    - every time we modify with Dockerfile, then my-manim-plus gets updated? - Yes, if you build the Docker image with the same tag (my-manim-plus) after making changes to the Dockerfile, the image will be updated with those changes. When you run `docker build -t my-manim-plus .`, it will create a new image based on the current state of your Dockerfile and tag it as "my-manim-plus". If you then save this image to a tar file using `docker save -o ~/Downloads/manim_image_tar my-manim-plus`, you will have the latest version of your modified image saved in that tar file.
```sh
docker save -o ~/Downloads/manim_image_tar my-manim-plus
```

### but need to save over again
<!-- docker save -o ~/Downloads/manim_image_tar my-manim-plus -->

### Load
docker load -i ~/Downloads/manim_image_tar

### next
docker run --rm -it     -v "/Users/rsatimov/Downloads/mnm:/manim"     manimcommunity/manim     manim -pql start.py HelloWorld

### Example
```python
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

```

