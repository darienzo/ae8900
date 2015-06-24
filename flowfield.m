%% Read in the velocity flowfield
% Using the output from OpenFoam read in the x,y,z velocity components for
% read in the computed flowfield
function data = flowfield(addr,alt0,scale)
if nargin<3
    scale = 1;
end

here = pwd;
tol = 0.001;

cd(addr);
filelist = dir(addr);
rawdata = struct('x',[],'y',[],'z',[],'ux',[],'uy',[],'uz',[]);
data = struct('x',[],'y',[],'z',[],'ux',[],'uy',[],'uz',[]);

for i=1:length(filelist)
    if ~filelist(i).isdir && ~isempty(regexp(filelist(i).name,'.raw'))
%         try
            fid = fopen(filelist(i).name);
            disp(strcat('Reading in',32,filelist(i).name));
            tmp = regexp(filelist(i).name,'(.raw)','split');
            nameparts = regexp(tmp{1},'[_]','split');
            line = fgetl(fid);
            while ischar(line)
                lineparts = regexp(line,'\s+','split');
                
                % skip comments
                if strcmp(lineparts(1),'#')
                    line = fgetl(fid);
                    continue
                end
                
                rawdata.x(end+1) = str2double(lineparts(1));
                rawdata.y(end+1) = str2double(nameparts(3));
                rawdata.z(end+1) = str2double(nameparts(4));
                rawdata.ux(end+1) = str2double(lineparts(2));
                rawdata.uy(end+1) = str2double(lineparts(3));
                rawdata.uz(end+1) = str2double(lineparts(4));
                line = fgetl(fid);
            end
            fclose(fid);
%         catch
%             error('Could not read file.  Must be .raw output from OpenFoam.');
%         end
    end
end

disp('Reformatting data');
xs = unique(rawdata.x);
ys = unique(rawdata.y);
zs = unique(rawdata.z);
[data.x,data.y,data.z] = meshgrid(xs,ys,zs);
dims = size(data.x);
wb = waitbar(0,'Processing');
N = dims(1)*dims(2)*dims(3);
n = 0;
for i=1:dims(1)
    for j=1:dims(2)
        for k=1:dims(3)
            indx = find(abs(rawdata.x-data.x(1,i,1))<tol);
            indy = find(abs(rawdata.y-data.y(j,1,1))<tol);
            indz = find(abs(rawdata.z-data.z(1,1,k))<tol);
            ind = intersect(intersect(indx,indy),indz);
            data.ux(i,j,k) = rawdata.ux(ind);
            data.uy(i,j,k) = rawdata.uy(ind);
            data.uz(i,j,k) = rawdata.uz(ind);
            n = n+1;
            waitbar(n/N);
        end
    end
end
close(wb);
% xc = (max(unique(rawdata.x)) - min(unique(rawdata.x)))/2;
% yc = (max(unique(rawdata.y)) - min(unique(rawdata.y)))/2;
% zc = (max(unique(rawdata.z)) - min(unique(rawdata.z)))/2;
% data.x = (data.x - xc)*scale;
% data.y = (data.y - yc)*scale;
% data.z = (data.z - zc)*scale + alt0;
disp('Saving data');
save('flowfield.mat','data')
cd(here);