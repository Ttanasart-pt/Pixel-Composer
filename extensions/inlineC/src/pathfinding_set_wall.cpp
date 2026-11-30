
#ifdef _WIN32
    #define cfunction extern "C" __declspec(dllexport)
#else
    #define cfunction extern "C"
#endif

#include <cstdint>
#include <vector>
#include <cmath>
#include <cstring>   // for memset
#include <algorithm> // for reverse

struct pixel {
uint8_t r;
uint8_t g;
uint8_t b;
uint8_t a;
};

struct vec2 {
int32_t x;
int32_t y;
};

int    surface_w, surface_h;
float* f;
float* g;
int*   successors;
int*   closed;
int    diagonal;
int    simplify;
int    reached;

float* mask;
vec2*  output;
float* draw;
float  drawLength;

float maskStart;
float maskEnd;

std::vector<int> open_list;
std::vector<int> path_list;

int   getIndex(int x, int y) { return y * surface_w + x; }
vec2  getVec2(int index)     { return {index % surface_w, index / surface_w}; }
float getWall(int x, int y)  { return mask[getIndex(x, y)]; }

int getSuccessor(int index, int* succ, float* dist) {
vec2 v = getVec2(index);
int  x = v.x;
int  y = v.y;
int  count = 0;

int  w = surface_w;
int  h = surface_h;

if(x > 0)   { succ[count] = getIndex(x - 1, y); dist[count++] = 1.0f; }
if(x < w-1) { succ[count] = getIndex(x + 1, y); dist[count++] = 1.0f; }
if(y > 0)   { succ[count] = getIndex(x, y - 1); dist[count++] = 1.0f; }
if(y < h-1) { succ[count] = getIndex(x, y + 1); dist[count++] = 1.0f; }

if(diagonal) {
if(x > 0   && y > 0)   { succ[count] = getIndex(x - 1, y - 1); dist[count++] = 1.4142f; }
if(x < w-1 && y > 0)   { succ[count] = getIndex(x + 1, y - 1); dist[count++] = 1.4142f; }
if(x > 0   && y < h-1) { succ[count] = getIndex(x - 1, y + 1); dist[count++] = 1.4142f; }
if(x < w-1 && y < h-1) { succ[count] = getIndex(x + 1, y + 1); dist[count++] = 1.4142f; }
}

return count;
}

cfunction double pathfinding_set_wall(   void* _p)  { mask     = (float*)_p; return 0.; }
cfunction double pathfinding_set_output( void* _o)  { output   = (vec2*)_o;  return 0.; }
cfunction double pathfinding_set_draw(   void* _d)  { draw     = (float*)_d; return 0.; }
cfunction double pathfinding_set_diagonal(double d) { diagonal = (int)d;     return 0.; }
cfunction double pathfinding_set_simplify(double s) { simplify = (int)s;     return 0.; }

cfunction double pathfinding_set_dimension(double sw, double sh) {
surface_w = (int)sw;
surface_h = (int)sh;
return 0.;
}

cfunction double pathfinding_get_draw_length() { return drawLength; }
cfunction double pathfinding_get_reached()     { return reached;    }

cfunction double pathfinding(double startx, double starty, double endx, double endy) {
int pixels = surface_w * surface_h;
int startIndex = getIndex((int)startx, (int)starty);
int endIndex   = getIndex((int)endx, (int)endy);

maskStart = getWall((int)startx, (int)starty);
maskEnd   = getWall((int)endx,   (int)endy);
if(maskStart != maskEnd) return -2;

int   succ[8];
float dist[8];

f          = new float[pixels];
g          = new float[pixels];
successors = new int[pixels];
closed     = new int[pixels];

memset(f,          0, sizeof(float) * pixels);
memset(g,          0, sizeof(float) * pixels);
memset(successors, 0, sizeof(int)   * pixels);
memset(closed,     0, sizeof(int)   * pixels);
memset(output,     0, sizeof(vec2)  * pixels);
memset(draw,       0, sizeof(float) * pixels);

open_list.clear();
path_list.clear();
open_list.push_back(startIndex);

int reach = 0;

while(!open_list.empty()) {
int minW     = 99999;
int minIndex = -1;
int minPos   = -1;

for(int i = 0; i < open_list.size(); i++) {
int index = open_list[i];
if(f[index] < minW) {
minW     = f[index];
minIndex = index;
minPos   = i;
}
}

if(minIndex == -1)       break;
if(minIndex == endIndex) { reach = 1; break; }

open_list.erase(open_list.begin() + minPos);
int succCount = getSuccessor(minIndex, succ, dist);
for(int i = 0; i < succCount; i++) {
int s = succ[i];
if(mask[s] != maskStart || closed[s]) continue;

vec2  suc2 = getVec2(s);
float gNew = g[minIndex] + dist[i];
float h    = std::abs((double)suc2.x - endx) + std::abs((double)suc2.y - endy);
float fNew = gNew + h;

if(fNew < f[s] || f[s] == 0) {
f[s] = fNew;
g[s] = gNew;
successors[s] = minIndex;

open_list.push_back(s);
}

if(s == endIndex) { reach = 1; break; }
}

closed[minIndex] = 1;
if(reach) break;
}

reached = reach;
if(reach == 0) return -1;

// path
drawLength = 1;
int current = endIndex;

while(current != startIndex) {
draw[current] = drawLength;
drawLength += 1.0;

path_list.push_back(current);
current = successors[current];
}

path_list.push_back(startIndex);
std::reverse(path_list.begin(), path_list.end());

int length = 0;

if(simplify) {
vec2 prev = getVec2(path_list[0]);
int  dirr = -1;
int  size = path_list.size();

output[length] = prev;
length++;

for(int i = 1; i < size; i++) {
vec2 curr = getVec2(path_list[i]);
int newDir = (curr.x - prev.x) + (curr.y - prev.y) * surface_w;

if(newDir != dirr) {
output[length] = prev;
dirr = newDir;
length++;
}

if(i == size - 1) {
output[length] = curr;
length++;
}

prev = curr;
}

} else {
for(int i = 0; i < path_list.size(); i++) {
int index = path_list[i];
output[i] = getVec2(index);
length++;
}
}

return length;
}

