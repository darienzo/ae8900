function [u,v,w] = get_local_vel(x,y,z)
global data

u = interp3(data.x,data.y,data.z,data.ux,x,y,z);
v = interp3(data.x,data.y,data.z,data.uy,x,y,z);
w = interp3(data.x,data.y,data.z,data.uz,x,y,z);