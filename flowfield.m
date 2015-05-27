%% Read in the velocity flowfield
% Using the output from OpenFoam read in the x,y,z velocity components for
% read in the computed flowfield
function data = flowfield(addr)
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
            nameparts = regexp(filelist(i).name,'[_\.]','split');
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
[data.x,data.y,data.z] = meshgrid(unique(rawdata.x),unique(rawdata.y),unique(rawdata.z));
dims = size(data.x);
for i=1:dims(1)
    for j=1:dims(2)
        for k=1:dims(3)
            indx = find(abs(rawdata.x-data.x(1,i,1))<tol);
            indy = find(abs(rawdata.y-data.y(j,1,1))<tol);
            indz = find(abs(rawdata.z-data.z(1,1,k))<tol);
            ind = intersect(intersect(indx,indy),indz);
            data.ux(i,j,k) = rawdata.ux(ind);
        end
    end
end
cd(here);