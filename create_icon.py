
from PIL import Image

img = Image.new('RGB', (512, 512), color = 'blue')
img.save('assets/images/icon.png', 'PNG')
