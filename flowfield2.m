%% Read in the velocity flowfield
% Using the output from OpenFoam read in the x,y,z velocity components for
% read in the computed flowfield
function data = flowfield2(addr,alt0,scale)
global Fx Fy Fz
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
    if ~filelist(i).isdir && ~isempty(regexp(filelist(i).name,'.csv'))
%         try
            fid = fopen(filelist(i).name);
            disp(strcat('Reading in',32,filelist(i).name));
            line = fgetl(fid);
            while ischar(line)
                if strcmp(line(1),'"')
                    line = fgetl(fid);
                    continue
                end
                lineparts = regexp(line,',','split');
                
                % skip comments
                if strcmp(lineparts(1),'#')
                    line = fgetl(fid);
                    continue
                end
                
                rawdata.x(end+1) = str2double(lineparts(5));
                rawdata.y(end+1) = str2double(lineparts(6));
                rawdata.z(end+1) = str2double(lineparts(7));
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
xs = rawdata.x';
ys = rawdata.y';
zs = rawdata.z';
ux = rawdata.ux';
uy = rawdata.uy';
uz = rawdata.uz';

Fx = TriScatteredInterp(xs,ys,zs,ux);
Fy = TriScatteredInterp(xs,ys,zs,uy);
Fz = TriScatteredInterp(xs,ys,zs,uz);
disp('Saving data');
save('flowfield.mat','Fx','Fy','Fz')
cd(here);