function [u,v,w] = get_local_vel(x,y,z)
global data

xmin = min(min(min(data.x)));   xmax = max(max(max(data.x)));
ymin = min(min(min(data.y)));   ymax = max(max(max(data.y)));
zmin = min(min(min(data.z)));   zmax = max(max(max(data.z)));
if x<xmin || x>xmax || y<ymin || y>ymax || z<zmin || z>zmax
    u = 0;
    v = 0;
    w = 0;
else
    u = interp3(data.x,data.y,data.z,data.ux,x,y,z);
    v = interp3(data.x,data.y,data.z,data.uy,x,y,z);
    w = interp3(data.x,data.y,data.z,data.uz,x,y,z);
end