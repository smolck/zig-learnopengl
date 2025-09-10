#version 330 core

out vec4 FragColor;

// in vec3 vertexColor;
in vec2 texCoord;

uniform sampler2D containerTexture;
uniform sampler2D awesomefaceTexture;

void main() {
  FragColor = 
    mix(texture(containerTexture, texCoord),
        texture(awesomefaceTexture, texCoord),
        0.2); // * vec4(vertexColor, 1.0);
}
