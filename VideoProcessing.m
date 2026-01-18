function [trial_1, trial_2, trial_3, trial_4, trial_5, trial_6] = analyze(a, b, c, maze_no, participant_no, id_no, file_loc_c)

%% Reading out the Raw from csv file into matlab
cd P1
Raw = readmatrix("Maze5_fixations.csv");
time = Raw(:, 4);
X_g = Raw(:, 6);
Y_g = Raw(:, 7);
X_c = Raw(:, 15);
Y_c = Raw(:, 16);
last_time = time(end,1);
Video_Prop = VideoReader("Maze5_scrn.mp4");
record_start = Video_Prop.Duration;
%% Calculating the actual start timing of the video recording
required_start_time = abs(last_time - record_start);
%% Synchronizing the time with respect to the video time:
if(time(end, 1)>record_start)
%% time_modified = (time - required_start_time);
%% Calling out the number of rows in time
bingo = length(time);
%% Start_pos determines the last position where time was less than required_start time
start_pos = 0;
for t = 1:bingo
if (time(t,1)<required_start_time)
   start_pos = t;
end
end
%% Therefore, the actually required start time should be one row after.
start_pos_req = start_pos + 1;
%% Deleting all elements less than our required time.
time(time<required_start_time) = [];
reshape(time, [], 1);
%% Synchronizing the time with respect to the video time:
time_modified = (time - required_start_time);
%% Chopping off other parameters:
X_g_new = X_g(start_pos_req:end);
Y_g_new = Y_g(start_pos_req:end);
X_c_new = X_c(start_pos_req:end);
Y_c_new = Y_c(start_pos_req:end);

end

if(time(end, 1)<=record_start)
    time_modified = (time + required_start_time);
     %% Chopping off other parameters:
    X_g_new = X_g(1:end);
    Y_g_new = Y_g(1:end);
    X_c_new = X_c(1:end);
    Y_c_new = Y_c(1:end);
end

speed_g = zeros(bingo,1);
speed_c = zeros(bingo,1);

for i = 1:bingo
    if i == 1
        speed_g(i) = 0;
        speed_c(i) = 0;
    else
        speed_g(i) = sqrt((X_g_new(i) - X_g_new(i-1))^2 + (Y_g_new(i) - Y_g_new(i-1))^2)/(time(i-1) - time(i));
        speed_c(i) = sqrt((X_c_new(i) - X_c_new(i-1))^2 + (Y_c_new(i) - Y_c_new(i-1))^2)/(time(i-1) - time(i));
    end
end
        

tX = [time_modified,X_c_new,Y_c_new,X_g_new,Y_g_new];
CursorGazeData = array2table(tX, 'VariableNames', {'Time' 'X-cursor' 'Y-cursor' 'X-gaze' 'Y-gaze'});

cd ..
%%% Pixel
%% A zero array is created and values are over-written as 0 and 1 depending on if star appears on screen or not.
array = zeros(1, height(time_modified));

Y_g_m =(Y_g_new)*1080;
Y_c_m = (Y_c_new)*1080;
X_c_m = X_c_new*1920;
X_g_m = X_g_new*1920;
X_vision  = 0.5*1920;
Y_vision = 1*1080;
Y_g_analysis = round(Y_g_m);
X_g_analysis = round(X_g_m);
lookup_array = zeros(height(time_modified), 1);
height_above_wall = zeros(height(time_modified),1);
perc_height_wall = zeros(height(time_modified),1);

speed_g = zeros(bingo,1);
speed_c = zeros(bingo,1);

for i = 1:bingo
    if i == 1
        speed_g(i) = 0;
        speed_c(i) = 0;
    else
        speed_g(i) = sqrt((X_g_m(i) - X_g_m(i-1))^2 + (Y_g_m(i) - Y_g_m(i-1))^2)/(time(i-1) - time(i));
        speed_c(i) = sqrt((X_c_m(i) - X_c_m(i-1))^2 + (Y_c_m(i) - Y_c_m(i-1))^2)/(time(i-1) - time(i));
    end
end
        


%% Rounding should avoid 0 values
for k = 1: height(X_g_analysis)
    if(X_g_analysis(k,1)==0)
        X_g_analysis(k,1) = 1;
    end

    if(Y_g_analysis(k,1)==0)
        Y_g_analysis(k,1) = 1;
    end
end

%% Using a for loop to go through video frames in all recorded times as per modified time in the csv file
% for t = 1: height(time_modified)
% Video_Prop.CurrentTime = time_modified(t, 1);
% vidFrame = Video_Prop.readFrame();
% 

numFrames = 0;

while hasFrame(Video_Prop)
vidFrame = readFrame(Video_Prop);    
numFrames = numFrames + 1;   
imagesc(vidFrame)
drawnow

[wall, wall_height, wall_start, wall_end] = va(vidFrame);
c1 = X_g_analysis(t,1)<=1920;
c2 = X_g_analysis(t,1) >= 0;
c3 = Y_g_analysis(t,1)<=1080;
c4 = Y_g_analysis(t,1) >= 0;

if (c1 && c2 && c3 && c4)
    lookup_array(t,1) = wall(abs(Y_g_analysis(t,1)), abs(X_g_analysis(t,1)));
end

c5 = X_g_analysis(t,1)>1920;
c6 = X_g_analysis(t,1)<0;
c7 = Y_g_analysis(t,1)>1080;
c8 = Y_g_analysis(t,1)<0;

if (c5 || c6 || c7 || c8)
    lookup_array(t,1) = 3;
end

if(lookup_array(t,1) == 1)
    height_above_wall(t,1) = abs(Y_g_analysis(t,1) - wall_end(1,X_g_analysis(t,1)));
    perc_height_wall(t,1) = (height_above_wall(t,1)./wall_height(1,X_g_analysis(t,1)))*100;
end

%% Comparing pixels

%% compare to yellow to indicate the end of the trial rgba(255,214,1,255) at (960, 810)
%% for the end of the trial, use txt file
%% go backwards, nd just subtract total time from end time to find start time
p1 = impixel([0,1920], [0,1080], vidFrame, 938, 250);
cond1 = false;
if(isequal(p1, [255, 207, 0]) || isequal(p1,[255, 208, 0]))
cond1 = true;    
end

p2 = impixel([0,1920], [0,1080], vidFrame, 876, 430);
cond2 = false;
if(isequal(p2, [255, 207, 0]) || isequal(p2,[255, 208, 0]))
cond2 = true;    
end

p3 = impixel([0,1920], [0,1080], vidFrame, 912, 401);
cond3 = false;
if(isequal(p3, [255, 207, 0]) || isequal(p3,[255, 208, 0]))
cond3 = true;    
end

p4 = impixel([0,1920], [0,1080], vidFrame, 731, 816);
cond4 = false;
if(isequal(p4, [255, 207, 0]) || isequal(p4,[255, 208, 0]))
cond4 = true;    
end

p5 = impixel([0,1920], [0,1080], vidFrame, 658, 481);
cond5 = false;
if(isequal(p5, [255, 207, 0]) || isequal(p5,[255, 208, 0]))
cond5 = true;    
end

p6 = impixel([0,1920], [0,1080], vidFrame, 1138, 458);
cond6 = false;
if(isequal(p6, [255, 220, 64]) || isequal(p6,[255, 221, 65]))
cond6 = true;    
end

p7 = impixel([0,1920], [0,1080], vidFrame, 1110, 677);
cond7 = false;
if(isequal(p7, [255, 222, 67]) || isequal(p7,[255, 221, 65]))
cond7 = true;    
end

imtrue = false;
if (cond1 || cond2 || cond3 || cond4 || cond5 || cond6 || cond7)
imtrue = true;
end

array(t) = imtrue;

end


%%%Process
matrixSep = int2str(array);
%% Generating a serial numbering
endval = size(array,2);
serial_matrix = 1: endval;

%%Some calculations

d_atg = (X_g_m - X_vision) + (Y_g_m - Y_vision)*1i;
d_ctg = (X_g_m - X_c_m) + (Y_g_m - Y_c_m)*1i;

distance_atg = abs(d_atg);
distance_ctg = abs(d_ctg);
theta_atg = angle(d_atg)*(180/pi);
theta_ctg = angle(d_ctg)*(180/pi);

%%Combining array and serial
concatenation = cat(1, array, serial_matrix, time_modified', X_g_m', Y_g_m', X_c_m', Y_c_m', lookup_array', distance_atg', distance_ctg', theta_atg', theta_ctg', height_above_wall', perc_height_wall');

for t = 1:size(concatenation, 2)
    if (concatenation(1,t) == 1)
        concatenation(2,t) = -1;
    end
end
count =1;
loopdeleted = false;
for t = 1:size(concatenation, 2)
    loopdeleted = false;
    if(concatenation(2,count) == -1)
        concatenation(:, count) = [];
        loopdeleted = true;
    end

    if(loopdeleted)
        count = count-1;
    end
   count = count+1;
end

pos_matrix = zeros(6,1);
pos_count = 1;

for i = 1: size(concatenation, 2)-1
    if((concatenation(2,i+1)-concatenation(2,i))>1)
        pos_matrix(pos_count) = i+1;
        pos_count = pos_count+1;
    end
end


if (pos_matrix(1,1) == 0)
    trial_1 = pos_matrix;
end
if(pos_matrix(1,1) ~= 0 && pos_matrix(2,1) == 0 )
trial_1 = concatenation(:, 1:pos_matrix(1,1)-1);
trial_2 = concatenation(:, pos_matrix(1,1):end);
end

if(pos_matrix(1,1) ~= 0 && pos_matrix(2,1) ~= 0 && pos_matrix(3,1) == 0 )
trial_1 = concatenation(:, 1:pos_matrix(1,1)-1);
trial_2 = concatenation(:, pos_matrix(1,1):pos_matrix(2,1)-1);
trial_3 = concatenation(:, pos_matrix(2,1):end);
end

if(pos_matrix(1,1) ~= 0 && pos_matrix(2,1) ~= 0 && pos_matrix(3,1) ~= 0 && pos_matrix(4,1) == 0 )
trial_1 = concatenation(:, 1:pos_matrix(1,1)-1);
trial_2 = concatenation(:, pos_matrix(1,1):pos_matrix(2,1)-1);
trial_3 = concatenation(:, pos_matrix(2,1):pos_matrix(3,1)-1);
trial_4 = concatenation(:, pos_matrix(3,1):end);
end


if(pos_matrix(1,1) ~= 0 && pos_matrix(2,1) ~= 0 && pos_matrix(3,1) ~= 0 && pos_matrix(4,1) ~= 0 && pos_matrix(5,1) == 0 )
trial_1 = concatenation(:, 1:pos_matrix(1,1)-1);
trial_2 = concatenation(:, pos_matrix(1,1):pos_matrix(2,1)-1);
trial_3 = concatenation(:, pos_matrix(2,1):pos_matrix(3,1)-1);
trial_4 = concatenation(:, pos_matrix(3,1):pos_matrix(4,1)-1);
trial_5 = concatenation(:, pos_matrix(4,1):end);
end

if(pos_matrix(1,1) ~= 0 && pos_matrix(2,1) ~= 0 && pos_matrix(3,1) ~= 0 && pos_matrix(4,1) ~= 0 && pos_matrix(5,1) ~= 0)
trial_1 = concatenation(:, 1:pos_matrix(1,1)-1);
loc_text1 = strcat(file_loc_c, '\', participant_no, '-maze', int2str(maze_no), '-1-', id_no, '.txt');
returned_1 = textraction(loc_text1, trial_1(3,:)', maze_no );
x_global = returned_1(:,1);
y_global = returned_1(:,2);
binary_roi = returned_1(:,3);
trial_1 = cat(1,trial_1, x_global', y_global', binary_roi');
add_1 = strcat(c, '\trial_1');
save(add_1, 'trial_1');

trial_2 = concatenation(:, pos_matrix(1,1):pos_matrix(2,1)-1);
loc_text2 = strcat(file_loc_c, '\', participant_no, '-maze', int2str(maze_no), '-2-', id_no, '.txt');
returned_2 = textraction(loc_text2, trial_2(3,:)', maze_no );
x_global = returned_2(:,1);
y_global = returned_2(:,2);
binary_roi = returned_2(:,3);
trial_2 = cat(1,trial_2, x_global', y_global', binary_roi');
add_1 = strcat(c, '\trial_2');
save(add_1, 'trial_2');

trial_3 = concatenation(:, pos_matrix(2,1):pos_matrix(3,1)-1);
loc_text3 = strcat(file_loc_c, '\', participant_no, '-maze', int2str(maze_no), '-3-', id_no, '.txt');
returned_3 = textraction(loc_text3, trial_3(3,:)', maze_no );
x_global = returned_3(:,1);
y_global = returned_3(:,2);
binary_roi = returned_3(:,3);
trial_3 = cat(1,trial_3, x_global', y_global', binary_roi');
add_1 = strcat(c, '\trial_3');
save(add_1, 'trial_3');

trial_4 = concatenation(:, pos_matrix(3,1):pos_matrix(4,1)-1);
loc_text4 = strcat(file_loc_c, '\', participant_no, '-maze', int2str(maze_no), '-4-', id_no, '.txt');
returned_4 = textraction(loc_text4, trial_4(3,:)', maze_no );
x_global = returned_4(:,1);
y_global = returned_4(:,2);
binary_roi = returned_4(:,3);
trial_4 = cat(1,trial_4, x_global', y_global', binary_roi');
add_1 = strcat(c, '\trial_4');
save(add_1, 'trial_4');

trial_5 = concatenation(:, pos_matrix(4,1):pos_matrix(5,1)-1);
loc_text5 = strcat(file_loc_c, '\', participant_no, '-maze', int2str(maze_no), '-5-', id_no, '.txt');
returned_5 = textraction(loc_text5, trial_5(3,:)', maze_no );
x_global = returned_5(:,1);
y_global = returned_5(:,2);
binary_roi = returned_5(:,3);
trial_5 = cat(1,trial_5, x_global', y_global', binary_roi');
add_1 = strcat(c, '\trial_5');
save(add_1, 'trial_5');

trial_6 = concatenation(:, pos_matrix(5,1):end);
loc_text6 = strcat(file_loc_c, '\', participant_no, '-maze', int2str(maze_no), '-6-', id_no, '.txt');
returned_6 = textraction(loc_text6, trial_6(3,:)', maze_no );
x_global = returned_6(:,1);
y_global = returned_6(:,2);
binary_roi = returned_6(:,3);
trial_6 = cat(1,trial_6, x_global', y_global', binary_roi');
add_1 = strcat(c, '\trial_6');
save(add_1, 'trial_6');
end


% %%%Video
% 
% %% Reading the video file
% Video_Prop = VideoReader(b);
% Folder = c;
% 
% %% Looping through all frames of the video
% 
% for t = 1: height(time_modified)
% Video_Prop.CurrentTime = time_modified(t, 1);
% vidFrame = Video_Prop.readFrame();
% vidFrame = insertShape(vidFrame, 'Line', [X_g_m(t, 1), Y_g_m(t,1), X_g_m(t,1), Y_g_m(t,1)], 'LineWidth', 7, 'Color', 'white');
% vidFrame = insertShape(vidFrame, 'Line', [X_vision, Y_vision, X_g_m(t,1), Y_g_m(t,1)], 'LineWidth', 7, 'Color', 'yellow');
% vidFrame = insertText(vidFrame, [X_g_m(t,1), Y_g_m(t,1)], "R_g", 'TextColor', 'yellow' );
% vidFrame = insertText(vidFrame, [X_c_m(t,1), Y_c_m(t,1)], "R_c", 'TextColor', 'green');
% BaseFileName = sprintf('%3.3d.png', t);
% FullFileName = fullfile(Folder, BaseFileName);
% imwrite(vidFrame, FullFileName, 'png');
% end


% %%%Trial
% %% Initializing fifure count as a global variable
% figcount = 1;
% %% Using a for loop to loop through data of all six trials
% for k = 1: 6
%     %%Device location and generating forder for saving data
% loc = c;
% eval(['myfolder =' '''' 'graph_t' int2str(k) '''' ';'])
% eval(['folder' int2str(k) '= mkdir([loc,filesep, myfolder]);'])
% %% Defining differet parameters
% eval(['time_t' int2str(k) '=trial_' int2str(k) '(3,:);'])
% eval(['X_g_t' int2str(k) '=trial_' int2str(k) '(4,:)*1920;'])
% eval(['Y_g_t' int2str(k) '=trial_' int2str(k) '(5,:)*1080;'])
% eval(['X_c_t' int2str(k) '=trial_' int2str(k) '(6,:)*1920;'])
% eval(['Y_c_t' int2str(k) '=trial_' int2str(k) '(7,:)*1080;'])
% eval(['D_t' int2str(k) '= (X_g_t' int2str(k) '- X_c_t' int2str(k) ')+ (Y_g_t' int2str(k) '- Y_c_t' int2str(k) ')*1i;'])
% eval(['Distance_t' int2str(k) '= abs(D_t' int2str(k) ');'])
% eval(['Distance_dy = abs(D_t' int2str(k) ');'])
% flc = size(Distance_dy, 1);
% for m = 1: flc
%     if(Distance_dy(m,1)>2202)
%          Distance_dy(m,1) = 2202;
%     end
% end
% %% Def
% eval(['Theta_t' int2str(k) '= angle(D_t' int2str(k) ')*(180/pi);'])
% %% Defining the vision point of the avatar
% X_vision  = 0.5*1920;
% Y_vision = 1*1080;
% %% Defining vision to cursor vector
% eval(['vision2cursor_t' int2str(k) ' = (X_c_t' int2str(k) ' - X_vision) +(Y_c_t' int2str(k) '- Y_vision)*1i;']);
% eval(['visual_vision2gaze_t' int2str(k) ' = D_t' int2str(k) ' + vision2cursor_t' int2str(k) ';']);
% eval(['visual_vision2gaze_mod_ty = abs(visual_vision2gaze_t' int2str(k) ');'])
% flb = size(visual_vision2gaze_mod_ty, 1);
% for m = 1: flb
%     if(visual_vision2gaze_mod_ty(m,1)>2202)
%          visual_vision2gaze_mod_ty(m,1) = 2202;
%     end
% end
% %% Distance vs time
% figure(figcount);
% figcount = figcount + 1;
% eval(['plot(time_t' int2str(k) ',Distance_dy);' ])
% eval(['axis([min(time_t' int2str(k) ') max(time_t' int2str(k) ') 0 2000]);'])
% %%alphad = "Max Distance  ";
% eval(['betad_' int2str(k) ' = num2str(max(Distance_t' int2str(k) '));'])
% xl = xlim;
% %Measures of central tendency
% eval(['text(xl(2)-10, 0.75*2000, append("Mean  ", num2str(mean(Distance_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.85*2000, append("Min  ", num2str(min(Distance_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.80*2000, append("Max  ", num2str(max(Distance_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.70*2000, append("Stdev  ", num2str(std(Distance_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.65*2000, append("Median  ", num2str(median(Distance_t' num2str(k) '))));'])
% eval(['title(' '''' 'Distance VS Time Trial' int2str(k) '''' ');'])
% %Labels and titles
% xlabel('Time (Seconds)');
% ylabel('Distance (Pixels)');
% eval(['initial_add1 = strcat(c,' '''' '\graph_t' int2str(k) '\dvt_t' int2str(k) '.png' '''' ');'])
% saveas(gcf,initial_add1);
% %% Angle vs time
% figure(figcount);
% figcount = figcount+1;
% eval(['plot(time_t' int2str(k) ',Theta_t' int2str(k) ');'])
% eval(['axis([min(time_t' int2str(k) ') max(time_t' int2str(k) ') -360 360]);'])
% xl = xlim;
% %Measures of central tendency
% eval(['text(xl(2)-10, 0.7*360, append("Mean  ", num2str(mean(Theta_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.8*360, append("Max  ", num2str(max(Theta_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.9*360, append("Min  ", num2str(min(Theta_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.6*360, append("Stdev  ", num2str(std(Theta_t' num2str(k) '))));'])
% eval(['text(xl(2)-10, 0.5*360, append("Median  ", num2str(median(Theta_t' num2str(k) '))));'])
% eval(['title(' '''' 'Angle VS Time Trial' int2str(k) '''' ');'])
% xlabel('Time (Seconds)');
% ylabel('Angle (Degrees)');
% eval(['initial_add2 = strcat(c,' '''' '\graph_t' int2str(k) '\avt_t' int2str(k) '.png' '''' ');'])
% saveas(gcf,initial_add2);
% %%Visual Vector vs Time
% figure(figcount);
% figcount = figcount+1;
% eval(['plot(time_t' int2str(k) ', visual_vision2gaze_mod_ty);'])
% eval(['axis([min(time_t' int2str(k) ') max(time_t' int2str(k) ') -1000 2000]);'])
% %% Measures of central tendency
% eval(['text(xl(2)-10, 0.75*2000, append("Mean  ", num2str(mean(abs(visual_vision2gaze_t' num2str(k) ')))));'])
% eval(['text(xl(2)-10, 0.70*2000, append("Stdev  ", num2str(std(abs(visual_vision2gaze_t' num2str(k) ')))));'])
% eval(['text(xl(2)-10, 0.65*2000, append("Median  ", num2str(median(abs(visual_vision2gaze_t' num2str(k) ')))));'])
% eval(['text(xl(2)-10, 0.80*2000, append("Max Dist  ", num2str(max(abs(visual_vision2gaze_t' num2str(k) ')))));'])
% eval(['text(xl(2)-10, 0.85*2000, append("Min Dist  ", num2str(min(abs(visual_vision2gaze_t' num2str(k) ')))));'])
% eval(['title(' '''' 'Visual Gaze vector VS Time Trial' int2str(k) '''' ');'])
% xlabel('Time(Seconds)');
% ylabel('Visual Distance');
% eval(['initial_add3 = strcat(c,' '''' '\graph_t' int2str(k) '\vgv_t' int2str(k) '.png' '''' ');'])
% saveas(gcf,initial_add3);
% end
% 
% 
% loc = c;
% myfolder0 = 'graph_allTrial';
% folder = mkdir([loc,filesep, myfolder0]);
% D = (X_g_m - X_c_m) + (Y_g_m - Y_c_m)*1i;
% Distance = abs(D);
% for k = 1: size(Distance, 1)
%     if(Distance(k,1)>2202)
%         Distance(k,1) = 2202;
%     end 
% end
% Theta = angle(D)*(180/pi);
% %%plotting graphs
% %%Distance VS Time
% figure(19);
% plot(time_modified, Distance);
% axis([min(time_modified) max(time_modified) 0 max(Distance)]);
% txt1 = append("Max Distance  ", num2str(max(Distance)));
% txt2 = append("Min Distance  ", num2str(min(Distance)));
% text(xl(2)-20, 0.50*2000, append("Mean  ", num2str(mean(Distance))));
% text(xl(2)-20, 0.60*2000, append("Stdev  ", num2str(std(Distance))));
% text(xl(2)-20, 0.70*2000, append("Median  ", num2str(median(Distance))));
% text(xl(2)-20, 0.80*2000, append("Max Dist  ", num2str(max(Distance))));
% text(xl(2)-20, 0.90*2000, append("Min Dist  ", num2str(min(Distance))));
% title('Distance vs Time Graph');
% xlabel('Time (Seconds)');
% ylabel('Distance (Pixels)');
% initial_add4 = strcat(c,'\graph_allTrial\dvt_tA.png');
% saveas(gcf, initial_add4);
% %%Angle vs Time
% figure(20);
% txt3 = append("Max angle", num2str(max(Theta)));
% txt4 = append("Min angle", num2str(min(Theta)));
% plot(time, Theta);
% axis([min(time_modified) max(time_modified) -360 360]);
% xl = xlim;
% text(xl(2)-20, 0.50*360, append("Mean  ", num2str(mean(Theta))));
% text(xl(2)-20, 0.60*360, append("Stdev  ", num2str(std(Theta))));
% text(xl(2)-20, 0.70*360, append("Median  ", num2str(median(Theta))));
% text(xl(2)-20, 0.80*360, append("Max Dist  ", num2str(max(Theta))));
% text(xl(2)-20, 0.90*360, append("Min Dist  ", num2str(min(Theta))));
% title('Angle vs Time Graph');
% xlabel('Time (Seconds)');
% ylabel('Angle (Degrees)');
% initial_add5 = strcat(c,'\graph_allTrial\avt_tA.png');
% saveas(gcf, initial_add5);
% 
% %% Visual Gaze vector
% X_vision  = 0.5*1920;
% Y_vision = 1*1080;
% vision2cursor = (X_c_m - X_vision) + (Y_c_m - Y_vision)*1i;
% visual_vision2gaze = D + vision2cursor;
% figure(21);
% vtg = abs(visual_vision2gaze);
% for k = 1: size(vtg, 1)
%     if(vtg(k,1)>2202)
%         vtg(k,1) = 2202;
%     end 
% end
% plot(time, vtg);
% %Calling out the limits out of x-axis
% xl=xlim;
% text(xl(2)-20, 0.50*2000, append("Mean  ", num2str(mean(abs(visual_vision2gaze)))));
% text(xl(2)-20, 0.60*2000, append("Stdev  ", num2str(std(abs(visual_vision2gaze)))));
% text(xl(2)-20, 0.70*2000, append("Median  ", num2str(median(abs(visual_vision2gaze)))));
% text(xl(2)-20, 0.80*2000, append("Max Dist  ", num2str(max(abs(visual_vision2gaze)))));
% text(xl(2)-20, 0.90*2000, append("Min Dist  ", num2str(min(abs(visual_vision2gaze)))));
% title('Visual Gaze vector - How far the person is looking  VS Time');
% xlabel('Time(Seconds)');
% ylabel('Visual Distance');
% initial_add6 = strcat(c,'\graph_allTrial\vgv_tA.png');
% saveas(gcf, initial_add6);
% 
end