%% Controller for Nonlinear Uncontrolled Model input GUI
function varargout = aerosim(varargin)
% AEROSIM MATLAB code for aerosim.fig
%      AEROSIM, by itself, creates a new AEROSIM or raises the existing
%      singleton*.
%
%      H = AEROSIM returns the handle to a new AEROSIM or the handle to
%      the existing singleton*.
%
%      AEROSIM('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in AEROSIM.M with the given input arguments.
%
%      AEROSIM('Property','Value',...) creates a new AEROSIM or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before aerosim_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to aerosim_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help aerosim

% Last Modified by GUIDE v2.5 07-Feb-2014 22:19:16

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @aerosim_OpeningFcn, ...
                   'gui_OutputFcn',  @aerosim_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before aerosim is made visible.
function aerosim_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to aerosim (see VARARGIN)

% Choose default command line output for aerosim
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes aerosim wait for user response (see UIRESUME)
% uiwait(handles.figure1);

% Set Trim, Plot, and Animate to on
set(findobj('Tag','trim_tag'),'Value',1);
set(findobj('Tag','plot_output'),'Value',1);
set(findobj('Tag','animate_output'),'Value',1);

% Set manual IC off
set(findobj('Tag','trim_inp_tag'),'Enable','off');
set(findobj('Tag','text3'),'Enable','off');
set(findobj('Tag','el0_tag'),'Enable','off');
set(findobj('Tag','ail0_tag'),'Enable','off');
set(findobj('Tag','rud0_tag'),'Enable','off');
set(findobj('Tag','dLEF0_tag'),'Enable','off');
set(findobj('Tag','alpha0_tag'),'Enable','off');
set(findobj('Tag','thrust0_tag'),'Enable','off');
set(findobj('Tag','text5'),'Enable','off');
set(findobj('Tag','text6'),'Enable','off');
set(findobj('Tag','text7'),'Enable','off');
set(findobj('Tag','text8'),'Enable','off');
set(findobj('Tag','text9'),'Enable','off');
set(findobj('Tag','text10'),'Enable','off');

% Set initial velocity, altitude, trim input, and tend
set(findobj('Tag','vel0_tag'),'String','250');
set(findobj('Tag','alt0_tag'),'String','9144');
set(findobj('Tag','trim_inp_tag'),'String','1');
set(findobj('Tag','tend_tag'),'String','30');


% --- Outputs from this function are returned to the command line.
function varargout = aerosim_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on button press in start_sim.
function start_sim_Callback(hObject, eventdata, handles)
% hObject    handle to start_sim (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
USETRIM = get(findobj('Tag','trim_tag'),'Value');
ACTIVECONTROL = get(findobj('Tag','retrim_tag'),'Value');
ANIMATE = get(findobj('Tag','animate_output'),'Value');
PLOT = get(findobj('Tag','plot_output'),'Value');

velocity = str2double(get(findobj('Tag','vel0_tag'),'String'));
altitude = str2double(get(findobj('Tag','alt0_tag'),'String'));
trim_inp = 0;
tend = str2double(get(findobj('Tag','tend_tag'),'String'));

if USETRIM
    el0 = 0;    ail0 = 0;   rud0 = 0;   dLEF0 = 0;
    alpha0 = 0;     thrust0 = 0;
    TRIM_COND = get(findobj('Tag','trim_cond_tag'),'Value');
    if TRIM_COND ~= 1
        trim_inp = str2double(get(findobj('Tag','trim_inp_tag'),'String'))*pi/180;
    end
else
    el0 = str2double(get(findobj('Tag','el0_tag'),'String'))*pi/180;
    ail0 = str2double(get(findobj('Tag','ail0_tag'),'String'))*pi/180;
    rud0 = str2double(get(findobj('Tag','rud0_tag'),'String'))*pi/180;
    dLEF0 = str2double(get(findobj('Tag','dLEF0_tag'),'String'))*pi/180;
    alpha0 = str2double(get(findobj('Tag','alpha0_tag'),'String'))*pi/180;
    thrust0 = str2double(get(findobj('Tag','thrust0_tag'),'String'))/100;
    TRIM_COND = 1;
end

% Start simulation
main(USETRIM,ACTIVECONTROL,ANIMATE,PLOT,el0,ail0,rud0,dLEF0,alpha0, ...
    thrust0,velocity,altitude,TRIM_COND,trim_inp,tend)


% --- Executes on button press in plot_output.
function plot_output_Callback(hObject, eventdata, handles)
% hObject    handle to plot_output (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of plot_output


% --- Executes on button press in animate_output.
function animate_output_Callback(hObject, eventdata, handles)
% hObject    handle to animate_output (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of animate_output


% --- Executes on button press in retrim_tag.
function retrim_tag_Callback(hObject, eventdata, handles)
% hObject    handle to retrim_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of retrim_tag


% --- Executes on button press in trim_tag.
function trim_tag_Callback(hObject, eventdata, handles)
% hObject    handle to trim_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of trim_tag
if ~get(hObject,'Value')
    % Set trim options to off
    set(findobj('Tag','trim_cond_tag'),'Enable','off');
    set(findobj('Tag','text4'),'Enable','off');
    set(findobj('Tag','trim_inp_tag'),'Enable','off');
    set(findobj('Tag','text3'),'Enable','off');
    set(findobj('Tag','retrim_tag'),'Enable','off');
    
    % Set manual IC on
    set(findobj('Tag','el0_tag'),'Enable','on');
    set(findobj('Tag','ail0_tag'),'Enable','on');
    set(findobj('Tag','rud0_tag'),'Enable','on');
    set(findobj('Tag','dLEF0_tag'),'Enable','on');
    set(findobj('Tag','alpha0_tag'),'Enable','on');
    set(findobj('Tag','thrust0_tag'),'Enable','on');
    set(findobj('Tag','text5'),'Enable','on');
    set(findobj('Tag','text6'),'Enable','on');
    set(findobj('Tag','text7'),'Enable','on');
    set(findobj('Tag','text8'),'Enable','on');
    set(findobj('Tag','text9'),'Enable','on');
    set(findobj('Tag','text10'),'Enable','on');
else
    % Set trim options to on
    set(findobj('Tag','trim_cond_tag'),'Enable','on');
    set(findobj('Tag','text4'),'Enable','on');
    set(findobj('Tag','trim_inp_tag'),'Enable','on');
    set(findobj('Tag','text3'),'Enable','on');
    set(findobj('Tag','retrim_tag'),'Enable','on');
    
    % Set manual IC off
    set(findobj('Tag','el0_tag'),'Enable','off');
    set(findobj('Tag','ail0_tag'),'Enable','off');
    set(findobj('Tag','rud0_tag'),'Enable','off');
    set(findobj('Tag','dLEF0_tag'),'Enable','off');
    set(findobj('Tag','alpha0_tag'),'Enable','off');
    set(findobj('Tag','thrust0_tag'),'Enable','off');
    set(findobj('Tag','text5'),'Enable','off');
    set(findobj('Tag','text6'),'Enable','off');
    set(findobj('Tag','text7'),'Enable','off');
    set(findobj('Tag','text8'),'Enable','off');
    set(findobj('Tag','text9'),'Enable','off');
    set(findobj('Tag','text10'),'Enable','off');
end


% --- Executes on selection change in trim_cond_tag.
function trim_cond_tag_Callback(hObject, eventdata, handles)
% hObject    handle to trim_cond_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns trim_cond_tag contents as cell array
%        contents{get(hObject,'Value')} returns selected item from trim_cond_tag
trim_cond = get(hObject,'Value');
if trim_cond == 1
    set(findobj('Tag','trim_inp_tag'),'Enable','off');
    set(findobj('Tag','text3'),'Enable','off');
else
    set(findobj('Tag','trim_inp_tag'),'Enable','on');
    set(findobj('Tag','text3'),'Enable','on');
end
    

% --- Executes during object creation, after setting all properties.
function trim_cond_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to trim_cond_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function vel0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to vel0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of vel0_tag as text
%        str2double(get(hObject,'String')) returns contents of vel0_tag as a double


% --- Executes during object creation, after setting all properties.
function vel0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to vel0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function alt0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to alt0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of alt0_tag as text
%        str2double(get(hObject,'String')) returns contents of alt0_tag as a double


% --- Executes during object creation, after setting all properties.
function alt0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to alt0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function trim_inp_tag_Callback(hObject, eventdata, handles)
% hObject    handle to trim_inp_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of trim_inp_tag as text
%        str2double(get(hObject,'String')) returns contents of trim_inp_tag as a double


% --- Executes during object creation, after setting all properties.
function trim_inp_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to trim_inp_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function el0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to el0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of el0_tag as text
%        str2double(get(hObject,'String')) returns contents of el0_tag as a double


% --- Executes during object creation, after setting all properties.
function el0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to el0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function ail0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to ail0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of ail0_tag as text
%        str2double(get(hObject,'String')) returns contents of ail0_tag as a double


% --- Executes during object creation, after setting all properties.
function ail0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to ail0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function rud0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to rud0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of rud0_tag as text
%        str2double(get(hObject,'String')) returns contents of rud0_tag as a double


% --- Executes during object creation, after setting all properties.
function rud0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to rud0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function dLEF0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to dLEF0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of dLEF0_tag as text
%        str2double(get(hObject,'String')) returns contents of dLEF0_tag as a double


% --- Executes during object creation, after setting all properties.
function dLEF0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to dLEF0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function alpha0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to alpha0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of alpha0_tag as text
%        str2double(get(hObject,'String')) returns contents of alpha0_tag as a double


% --- Executes during object creation, after setting all properties.
function alpha0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to alpha0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function thrust0_tag_Callback(hObject, eventdata, handles)
% hObject    handle to thrust0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of thrust0_tag as text
%        str2double(get(hObject,'String')) returns contents of thrust0_tag as a double


% --- Executes during object creation, after setting all properties.
function thrust0_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to thrust0_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end



function tend_tag_Callback(hObject, eventdata, handles)
% hObject    handle to tend_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: get(hObject,'String') returns contents of tend_tag as text
%        str2double(get(hObject,'String')) returns contents of tend_tag as a double


% --- Executes during object creation, after setting all properties.
function tend_tag_CreateFcn(hObject, eventdata, handles)
% hObject    handle to tend_tag (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
