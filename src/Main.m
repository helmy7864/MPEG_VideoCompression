%% This is a video compression project based on H.264 Standard.
% --> The project is done to have one new reference frame each second and the other frames are predicted based on the last reference frame with accumulated errors from the last predicted new frame
% --> All steps are illustrated step by step in the code below
% Comparison between the Quantization Results for fallingKid video (4sec):
% For the low quantization table:
% compression ratio : 11.0469
% elapsed time: 876.64 --> around 15 min
% For the high quantization Table:
% compression ratio : 20.8454
% elapsed time: 594.54 --> around 10 min
% Evaluation Test:
% Contributers' side of view:
% the quality of the video for the low quantization is very near to the original image.
% however the one for the high quantization is less with clear difference, but in the
% side of compression and the time taken for the code the high quantization is better.
% So, contribution evaluation to the process is 5 (based on the seen video and the compression ratios and time)
% Mean for the Q1 video is 5
% Mean for Q2 video is 4
% these scores are related to the original one.
% ------------------------------------------------------------------------------------------------------------
% ----> Although this knowledge didn't achived in the real size of the video, the video size of high quantization is larger than the origianl and the one with the low quantization. It seems like there is a special way the pc treats with frames concatination.
% Others' side of view:
% Mean for the Q1 video is --> 5  + 5 + 5 +5 --> average 5
% Mean for Q2 video is --> 5 + 3.5 + 5 + 5 --> average 4.625 nearly 5
% these scores are related to the original one.
clear;
clc;

tic %calculating the time of the run
%% Video Reading
% Note: VideoReader()  returns object of the video which have lots of variables --> NumFrames , Durations , FrameRates ,etc.
video  = VideoReader("movingKid.mp4");  

% Getting the Useful variables from video object entered
Frames_Number = video.NumFrames;
Video_Duration = video.Duration; %---> one reference frame for each second
framesPerSec = video.FrameRate;
%% Preparing the video for the reconstructed frames
Q = 2;  % 1--> low quantization table  2 --> high quantization table

folder = pwd; 
video_final = VideoWriter('yourvideoQ2','MPEG-4'); % Create the video object
%initializing the frame rate of the new video with the same one of the original
video_final.FrameRate = video.FrameRate; 
open(video_final); % Open the file for writing
%% Other Frames

% To calculate the comperession ration at the end
bits_before =0;
bits_after = 0;

for i = 1:Frames_Number

% The if statement to resend the reference frame every one second

    %the frame is sent is its number equal to multible of frame per second
    if rem(i - 1, ceil(framesPerSec)) == 0


        frame1 = get_frame(video,i);

        %compressing the reference frame
        [Recieved_frame,b_before,b_after] =JPEG(frame1,Q);
        
        %contribution to calculating the compression ratio
        bits_before = bits_before + b_before;
        bits_after = bits_after + b_after;


        Recieved_frame = uint8(Recieved_frame);
        Recieved_Ref_Frame = Recieved_frame;

    %The else statment to send the difference frame not the original message
    else
        frame2 = get_frame(video,i);
    
%% First : Dividing the current frame into 8*8 blocks
        [r2,c2] = size(frame2); %360*480
        rows = 8*ones(1,r2/8);
        columns = 8*ones(1,c2/8);
        ImBlocks = mat2cell(double(frame2),rows,columns);
%% Second : Matching each macroblock in the current frame with the reference frame
        difference_matrix = ImBlocks;
% to be able to enter the motion vector to the JPEG
% It is constructed as the divided current frame into macroblocks
% with the motion vector information in the first row and first two columns
% and the rest of the matrix is zeros
        motion_vector = cell(length(ImBlocks(:,1)),length(ImBlocks(1,:)));
        motion_vector(:,:) = {zeros(8)};
        
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%Searching by the blocks through searching areas
% new frame
%----------                        --xx------       ---xx-----       ----xx----     
%----------                        --xx------       ---xx-----       ----xx----                      
%----xx----  first interation ---> ----------  ---> ----------  ---> ----------  
%----xx----                        ----------       ----------       ----------
%----------                        ----------       ----------       ----------
%----------                        ----------       ----------       ----------

%-----xx---       ------xx--       ----------       ----------        ----------     
%-----xx---       ------xx--       --xx------       ---xx-----        ----xx----                     
%----------  ---> ----------  ---> --xx------  ---> ---xx-----        ----xx---- 
%----------       ----------       ----------       ----------  --->  ----------
%----------       ----------       ----------       ----------        ----------
%----------       ----------       ----------       ----------        ----------

%----------       ----------       ----------       ----------        ----------     
%-----xx---       ------xx--       ----------       ----------        ----------                     
%-----xx---  ---> ------xx--  ---> --xx------  ---> ---xx-----        ----xx---- 
%----------       ----------       --xx------       ---xx-----  --->  ----xx----
%----------       ----------       ----------       ----------        ----------
%----------       ----------       ----------       ----------        ----------

%----------       ----------       ----------       ----------        ----------     
%----------       ----------       ----------       ----------        ----------                     
%-----xx---  ---> ------xx--  ---> ----------  ---> ----------        ---------- 
%-----xx---       ------xx--       --xx------       ---xx-----  --->  ----xx----
%----------       ----------       --xx------       ---xx-----        ----xx----
%----------       ----------       ----------       ----------        ----------

%----------       ----------       ----------       ----------        ----------     
%----------       ----------       ----------       ----------        ----------                     
%----------  ---> ----------  ---> ----------  ---> ----------        ---------- 
%-----xx---       ------xx--       ----------       ----------  --->  ----------
%-----xx---       ------xx--       --xx------       ---xx-----        ----xx----
%----------       ----------       --xx------       ---xx-----        ----xx----

%                             ****************************************************  
%----------       ----------  *    ----------       ----------        ---------- *   
%----------       ----------  *    ----------       ----------        ---------- *                   
%----------  ---> ----------  *      STOP AND CHOOSE THE NEXT BLOCK TO MATCH     *
%----------       ----------  *      _______________________________________     *
%-----xx---       ------xx--  *    ----------       ----------        ---------- *
%-----xx---       ------xx--  *    ----------       ----------        ---------- *
%                             ****************************************************


% [r1,c1] = size(old_frame)           [r2,c2] = size(new_frame)
% let k = dimBlock - 1 

%                                    new Block n,m  ---> n + k , m + k 

%                                    i = n - dimBlock -> n + k + dimBlock
%                                        n - dimBlock -------> n + 2 * dimBlock -1      

%                                    j = m - dimBlock -> m + k + dimBlock
%                                    n - dimBlock -------> n + 2 * dimBlock -1     

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%  ERROR HANDLING  %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% limit of error --> when n + 2 * dimBlock -1 > dimension of the old image --> r1
% limit of error --> when m + 2 * dimBlock -1 > dimension of the old image --> c1

% limit of error --> n - dimBlock <= 0             --> 1
% limit of error --> m - dimBlock <= 0             --> 1
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        for r = 1: length(ImBlocks(:,1))
            for c = 1: length(ImBlocks(1,:))
                Macro_block = cell2mat(ImBlocks(r,c));
        
                %search region
                current_i_start = 8*r - 7;
                current_j_start = 8*c - 7;
                MacroBlock_size = length(Macro_block(1,:));
                Ref_frame_size = size(frame1);
                [i_start,j_start ,i_final,j_final] = searchRegion(current_i_start,current_j_start,MacroBlock_size,Ref_frame_size);
                
                %Matching blocks
                search_Area = [i_start,j_start ,i_final,j_final];
                [i_diff,j_diff ,diff_Macro_Block] = MatchingBlocks(Macro_block,frame1,search_Area,current_i_start,current_j_start);
                
                
                difference_matrix(r,c) = num2cell(diff_Macro_Block,[1 2]);
                
                %motion vector
                cel = zeros(8);
                cel(1,1) = i_diff;
                cel(1,2) = j_diff;
                motion_vector(r,c) = num2cell(cel,[1 2]);
            end
        end
%% JPEG
        %current frame diferrence
        J_PEG_Input = uint8(cell2mat(difference_matrix));
        [Recieved_diff_frame,b_before,b_after] = JPEG(J_PEG_Input,Q);
       
        %contribution to calculating the compression ration of the video
        bits_before = bits_before + b_before;
        bits_after = bits_after + b_after;

        %Current frame motion vector
        J_PEG_Input = uint8(cell2mat(motion_vector));
        [Recieved_motion_vector,b_before,b_after] = JPEG(J_PEG_Input,Q);
%% Formating
        [r2,c2] = size(Recieved_diff_frame); %360*480
        rows = 8*ones(1,r2/8);
        columns = 8*ones(1,c2/8);
        Recieved_diff_frame = mat2cell(double(Recieved_diff_frame),rows,columns);
        Recieved_motion_vector = mat2cell(double(Recieved_motion_vector),rows,columns);
%% Reconstructing the frames
        %recieved:
        %reference frame
        %difference_matrix
        %motion vector:
        %difference_i,difference_j
        
        RecievedImage = Recieved_diff_frame;
        blockSize = 8;
        index = 1;
        for r = 1: length(RecievedImage(:,1))
            for c = 1: length(RecievedImage(1,:))
                motion = cell2mat(Recieved_motion_vector(r,c));
                difference_i = motion(1,1);
                difference_j = motion(1,2);
                Ref_frame_block = RefBlock(r,c,difference_i,difference_j,blockSize,Recieved_Ref_Frame);
                RecievedImage(r,c) = num2cell((Ref_frame_block + cell2mat(RecievedImage(r,c))),[1 2]);
            end
        end
        Recieved_frame = uint8(cell2mat(RecievedImage));
    end
% Put the frame into a video
    writeVideo(video_final,Recieved_frame); % Write the image to file.
    
end
close(video_final)

% Calculating the compression ratio
compression_ratio = bits_before/bits_after

%the time the running end at:
toc

% Commets :
% the video is saves with name we declared in the section of preparation in the same folder of this file.
% The compression ratio is on the right hand if you run this code in livescript0
% Do not be scared if you found the compressed file larger in size this is due to some strange proccesses in the pc.
% So, this project simulates the communication compression between sender and reciever and not the actual compression done on the real world
%% Team:
% Youssef Mahmoud Mohamed  201901093
% Hossam Ashraf Fathy                201901098
% Mohamed Helmy ElMalkh         201900859
