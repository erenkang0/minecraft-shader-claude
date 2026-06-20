// Paylaşılan gövde: vanilla gökyüzü/güneş/ay çizimini bastır (kendi gökyüzümüzü deferred çiziyor).
void main(){
    gl_Position = gl_ProjectionMatrix * gl_ModelViewMatrix * gl_Vertex;
}
