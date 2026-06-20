// Tam-ekran geçiş vertex'i (deferred/composite/final ortak kullanır).
out vec2 texcoord;
void main(){
    gl_Position = gl_ProjectionMatrix * gl_ModelViewMatrix * gl_Vertex;
    texcoord = gl_MultiTexCoord0.xy;
}
