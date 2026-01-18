%function [incorrect] = CursorGazeData_Haki(p_id)

topLevelFolder = '/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data'; % or whatever, such as 'C:\Users\John\Documents\MATLAB\work'
% Get a list of all files and folders in this folder.
files = dir(topLevelFolder);
% Get a logical vector that tells which is a directory.
dirFlags = [files.isdir];
% Extract only those that are directories.
subFolders = files(dirFlags); % A structure with extra info.
% Get only the folder names into a cell array.
subFolderNames = {subFolders(3:end).name} % Start at 3 to skip . and ..
% Optional fun : Print folder names to command window.
n_participants = length(subFolderNames);


mazes = [5,6,8,11,12];

for k = 1 : n_participants
    fprintf('Sub folder #%d = %s\n', k, subFolderNames{k});
    p_id = subFolderNames{k};
    id_divider = split(p_id,'.');
    year = id_divider(1); %2017
    month = id_divider(2); %"01"
    id_divider_day = split(id_divider(3),'_');
    day = id_divider_day(1); %"03"
    id = id_divider_day(2)+"."+id_divider(4)+"."+id_divider(5); %"12.58.10"
    r = 1;
    cnt = 1;
    incorrect = ones(1,30);
    for w = 1:5  
        maze = mazes(w);

        fixname = "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/Maze"+maze+"_fixations.csv";
        Raw = readmatrix(fixname);
        time = Raw(:, 4);
        X_g = Raw(:, 6)*1920;
        Y_g = Raw(:, 7)*1080;
        X_c = Raw(:, 15)*1920;
        Y_c = Raw(:, 16)*1080;
        last_time = time(end,1);
        vidname = "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/Maze"+maze+"_scrn.mp4";
        Video_Prop = VideoReader(vidname);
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


        t = length(time_modified);
        distance  = ones(t, 1);
        velocity  = ones(t, 1);
        angle = ones(t,1);
        vangle = ones(t,1);
        xvector = 0;
        direction = 1;

        for x = 2:t
            coeff = 0.0264583333; % converting pixels to cm
            xvector = X_g_new(x) - X_g_new(x-1);
            if(xvector >= 0)
                direction = 1; % angle changed to the right
            else
                direction = -1; % angle changed to the left
            end
            R = 65; % distance between eyes and computer screen is 60 cm
            distance(x) = coeff*sqrt((X_g_new(x)-X_g_new(x-1))^2+(Y_g_new(x)-Y_g_new(x-1))^2); % cm
            velocity(x) = distance(x)/(time_modified(x)-time_modified(x-1)); % cm per s
            angle(x) = 2*direction*rad2deg(asin(distance(x)/(2*R))); % degrees
            vangle(x) = abs(angle(x)/(time_modified(x)-time_modified(x-1))); % degrees per s
        end

        tX = [time_modified,X_c_new,Y_c_new,X_g_new,Y_g_new, distance, velocity, angle, vangle];
        CursorGazeData = array2table(tX, 'VariableNames', {'Time' 'X-cursor' 'Y-cursor' 'X-gaze' 'Y-gaze' 'change in gaze' 'gaze velocity' 'angle' 'angle velocity'});

        %%

        % count = 0;
        % timeX = table2array(maze5trial1(:,1));
        % tarr = ones(height(timeX),1);
        % anglevelocity5t1 = table2array(maze5trial1(:,9));
        % for z = 1:height(timeX)
        %     if(anglevelocity5t1(z,1)>=30)
        %         disp(anglevelocity5t1(z,1))
        %         count = count + 1;
        %         tarr(count,1) = timeX(z,1)-timeX(1,1);
        %     end
        % end

        gt = importdata("groundtruth"+maze+".txt",",");
        sizeg = height(gt.data(:,1));
        gt_text = gt.textdata;
        timegt = strings(sizeg,1);
        xaxisg = ones(sizeg,1);
        yaxisg = gt.data(:,1);
        xcellg = ones(sizeg,1);
        ycellg = ones(sizeg,1);

        divt1 = "";
        divt2 = "";
        for q = 1:sizeg
            divt1 = split(gt_text(q),' ');
            divt2 = split(divt1(1),'T');
            timegt(q,1) = string(divt2{2});
            xcellg(q) = round(str2double(divt1(2))/64);
            ycellg(q) = round(yaxisg(q)/64);
        end

        groundtruthT = array2table([timegt,xcellg,ycellg], 'VariableNames', {'time' 'x-cell' 'y-cell'});


        vidEnd = ones(6,1);
        r = 1;
        while(hasFrame(Video_Prop))
            frame = readFrame(Video_Prop);
            p1 = impixel([0,1280], [0,800], frame, 700, 424);
            %disp(p1)
            %imshow(frame);
            if(r == 1 && p1(1) == 255 && p1(2) >= 222 && p1(2) <= 226 && p1(3) >= 65 && p1(3) <= 68)
                %isequal(p1, [255,224,67]) || isequal(p1, [255,223,67]))
                vidEnd(r,1) = Video_Prop.CurrentTime;
                r = r + 1;
            elseif(r == 6 && p1(1) >= 40 && p1(1) <= 48 && p1(2) >= 50 && p1(2) <= 54 && p1(3) >= 128 && p1(3) <= 136 && Video_Prop.CurrentTime - vidEnd(r-1,1) > 3)
                %isequal(p1, [44,52,132]) 
                vidEnd(r,1) = Video_Prop.CurrentTime;
                r = r + 1;  
            elseif(r > 1 && r < 6 && p1(1) == 255 && p1(2) >= 222 && p1(2) <= 226 && p1(3) >= 65 && p1(3) <= 68 && Video_Prop.CurrentTime - vidEnd(r-1,1) > 3)
                vidEnd(r,1) = Video_Prop.CurrentTime;
                r = r + 1;
            end
        end


        % while(hasFrame(Video_Prop))
        %     frame = readFrame(Video_Prop);
        %     p1 = impixel([0,1280], [0,800], frame, 700, 424);
        %     disp(p1)
        %     imshow(frame);
        %     if(isequal(p1, [255,224,67]) & Video_Prop.CurrentTime - vidEnd > 3)
        %         vidEnd1 = Video_Prop.CurrentTime;
        %         break
        %     end
        % end

        % ind = ones(6,1);
        % ind1 = ones(6,1);
        % 
        % for q = 1:6
        %     ind(q) = interp1(double(time_modified),1:t,vidEnd(q) - seconds(m5t1dur),'nearest');
        %     ind1(q) = interp1(double(time_modified),1:t,vidEnd(q),'nearest');
        % end

        txtfiles = ["/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/"+year+"."+month+"."+day+"_"+id+"_1-maze"+maze+"-1-"+year+month+day+".txt",
                    "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/"+year+"."+month+"."+day+"_"+id+"_1-maze"+maze+"-2-"+year+month+day+".txt",
                    "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/"+year+"."+month+"."+day+"_"+id+"_1-maze"+maze+"-3-"+year+month+day+".txt",
                    "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/"+year+"."+month+"."+day+"_"+id+"_1-maze"+maze+"-4-"+year+month+day+".txt",
                    "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/"+year+"."+month+"."+day+"_"+id+"_1-maze"+maze+"-5-"+year+month+day+".txt",
                    "/Users/khakiss/Documents/MATLAB/Eye Tracking/Eye-Tracking-Dyslexia/Data/"+p_id+"/"+year+"."+month+"."+day+"_"+id+"_1-maze"+maze+"-6-"+year+month+day+".txt"];
                % txtfiles = ["P1/2017.01.03_12.58.10_1-maze5-1-20170103.txt",
        %             "P1/2017.01.03_12.58.10_1-maze5-2-20170103.txt",
        %             "P1/2017.01.03_12.58.10_1-maze5-3-20170103.txt",
        %             "P1/2017.01.03_12.58.10_1-maze5-4-20170103.txt",
        %             "P1/2017.01.03_12.58.10_1-maze5-5-20170103.txt",
        %             "P1/2017.01.03_12.58.10_1-maze5-6-20170103.txt"];
        for b = 1:6
            incorrect_count = 0;
            try
                m5t1 = importdata(txtfiles(b),",");
            catch
                break;
            end
            size = height(m5t1.data(:,1));
            trial_text = m5t1.textdata;

            xaxis = ones(size,1);
            yaxis = m5t1.data(:,1);
            xcell = ones(size,1);
            ycell = ones(size,1);
            timem5t1 = strings(size,1);

            div1 = "";
            div2 = "";
            hr = 0;
            min = 0;
            sec = 0;
            ms = 0;
            for p = 1:size
                div1 = split(trial_text(p),' ');
                div2 = split(div1(1),'T');
                timem5t1(p,1) = string(div2{2});
                xcell(p,1) = round(str2double(div1(2))/64);
                ycell(p,1) = round(yaxis(p)/64);
            end

            maze5trial1T = array2table([timem5t1,xcell,ycell], 'VariableNames', {'time' 'x-cell' 'y-cell'});
            %tarrt = array2table(tarr);

            m5t1start = datetime(maze5trial1T{1,1},'InputFormat','HH:mm:ss.SSS');
            m5t1start.Format = 'HH:mm:ss.SSS';

            m5t1end = datetime(maze5trial1T{size,1},'InputFormat','HH:mm:ss.SSS');
            m5t1end.Format = 'HH:mm:ss.SSS';

            m5t1dur = m5t1end - m5t1start;

            ind = interp1(double(time_modified),1:t,vidEnd(b) - seconds(m5t1dur),'nearest');
            ind1 = interp1(double(time_modified),1:t,vidEnd(b),'nearest');

            portion1 = CursorGazeData(ind:ind1,:);
            count1 = 0;
            timeX = table2array(portion1(:,1));
            tarr = ones(height(timeX),1);
            anglevelocity5t1 = table2array(portion1(:,9));
            for z = 1:height(timeX)
                if(anglevelocity5t1(z,1)>=30)
                    %disp(anglevelocity5t1(z,1))
                    count1 = count1 + 1;
                    tarr(count1,1) = timeX(z,1)-timeX(1,1);
                end
            end
            
            
            
            
            
            n = 1;
            while tarr(n,1) ~= 1
                timedif = tarr(n,1);
                ms = timedif*1000;
                for c = 2:size
                    text = {maze5trial1T{1,1}; maze5trial1T{c,1}};
                    textmat = [text{:}].';
                    dl = text2duration(textmat,'hh:mm:ss.SSS');
                    difference = milliseconds(diff(dl));
                    saccadic_xcell = 0;
                    saccadic_ycell = 0;
                    next_xcell = 0;
                    next_ycell = 0;
                    gt_xcell = 0;
                    gt_ycell = 0;
                    next_gt_xcell = 0;
                    next_gt_ycell = 0;
                    if ms - difference <= 100 && ms - difference >= 0
                        saccadic_xcell = xcell(c);
                        saccadic_ycell = ycell(c);
                        %fprintf('%s time %f xcell and %f ycell\r',textmat(2,1),xcell(c),ycell(c))
                        for u = c+1:size
                            if xcell(c) >= 22 && ycell(c)>= 22
                                next_xcell = xcell(c);
                                next_ycell = ycell(c);
                                %fprintf('%s time %f next xcell and %f next ycell\r',textmat(2,1),xcell(c),ycell(c))
                                break
                            elseif xcell(u) ~= xcell(c) || ycell(u) ~= ycell(c)
                                next_xcell = xcell(u);
                                next_ycell = ycell(u);
                                %fprintf('%s time %f next xcell and %f next ycell\r',textmat(2,1),xcell(u),ycell(u))
                                break
                            end
                        end
    %                     for v = u+1:size
    %                         if xcell(u) >= 22 && ycell(u)>= 22
    %                             fprintf('%s time %f second next xcell and %f second next ycell\r',textmat(2,1),xcell(u),ycell(u))
    %                             break
    %                         elseif xcell(u) ~= xcell(v) || ycell(u) ~= ycell(v)
    %                             fprintf('%s time %f second next xcell and %f second next ycell\r',textmat(2,1),xcell(v),ycell(v))
    %                             break
    %                         end
    %                     end
                        minc = 1;
                        for d = 1:sizeg
                            distT = sqrt(((xcell(c)-xcellg(d))^2)+((ycell(c)-ycellg(d))^2));
                            if distT < sqrt(((xcell(c)-xcellg(minc))^2)+((ycell(c)-ycellg(minc))^2))
                                minc = d;
                            end
                        end
                        gt_xcell = xcellg(minc);
                        gt_ycell = ycellg(minc);
                        %fprintf('%s time %f xcellg and %f ycellg\r',textmat(2,1),xcellg(minc),ycellg(minc))
                        for s = minc:sizeg
                            if xcellg(minc) >= 22 && ycellg(minc)>= 22
                                next_gt_xcell = xcellg(minc);
                                next_gt_ycell = ycellg(minc);
                                %fprintf('%s time %f next xcellg and %f next ycellg\r',textmat(2,1),xcellg(minc),ycellg(minc))
                                break
                            elseif xcellg(s) ~= xcellg(minc) || ycellg(s) ~= ycellg(minc)
                                next_gt_xcell = xcellg(s);
                                next_gt_ycell = ycellg(s);
                                %fprintf('%s time %f next xcellg and %f next ycellg\r',textmat(2,1),xcellg(s),ycellg(s))
                                break
                            end
                        end
    %                     for b = s:size
    %                         if xcell(s) >= 22 && ycell(s)>= 22
    %                             fprintf('%s time %f second next xcellg and %f second next ycellg\r',textmat(2,1),xcell(s),ycell(s))
    %                             break
    %                         elseif xcell(s) ~= xcell(b) || ycell(s) ~= ycell(b)
    %                             fprintf('%s time %f second next xcellg and %f second next ycellg\r',textmat(2,1),xcell(b),ycell(b))
    %                             break
    %                         end
    %                     end
                        x1 = gt_xcell-saccadic_xcell;
                        x2 = gt_ycell-saccadic_ycell;
                        x3 = next_gt_xcell - next_xcell;
                        x4 = next_gt_ycell - next_ycell;
                        %fprintf('x1 %f x2 %f x3 %f x4 %f\r',x1,x2,x3,x4)
                        if abs(x1)>=2 || abs(x2)>=2 || abs(x3)>=2 || abs(x4)>=2
                            incorrect_count = incorrect_count + 1;
                        end
                        break;
                    end    
                end
                n = n + 1;       
            end
            incorrect(1,cnt) = incorrect_count/(n-1);
            %disp(incorrect(1,cnt));
            cnt = cnt + 1;
        end
    end

    disp(incorrect)
end