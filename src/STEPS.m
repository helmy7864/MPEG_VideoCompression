clear
clc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%            TAKE CARE! THIS FILE IS JUST FOR ILLUSTRATION           %
%            AND IT DOES NOT CONSTRUCT THE RECIEVED VIDEO            %
%            IT JUST SHOW THE TWO STEPS OF ENCODING AND              %
%            DECODING FOR TWO FRAME AND SHOW ALL STEPS               %
%            BEHIND THE SENE                                         %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

video  = VideoReader("Trial.mp4");

Frames_Number = video.NumFrames;
Video_Duration = video.Duration; %---> one reference frame for each second
framesPerSec = video.FrameRate;

% Reference frame
frame1 = get_frame(video,1);
imshow(frame1)


frame2 = get_frame(video,2);
imshow(frame2)


%Dividing the current frame into 8*8 blocks
[r2,c2] = size(frame2) %360*480
rows = 8*ones(1,r2/8);
columns = 8*ones(1,c2/8);

ImBlocks = mat2cell(double(frame2),rows,columns)
[rowB,columnB]= size(ImBlocks);
%% Matching each macroblock in the current frame with the reference frame
difference_matrix = ImBlocks;
difference_i = zeros(1,length(ImBlocks(:,1)) * length(ImBlocks(1,:)));
difference_j = zeros(1,length(ImBlocks(:,1)) * length(ImBlocks(1,:)));
index = 1;

%motion vector 
motion_vector = cell(length(ImBlocks(:,1)),length(ImBlocks(1,:)));
motion_vector(:,:) = {zeros(8)};
%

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
        
        difference_i(index) = i_diff;
        difference_j(index) = j_diff;
        difference_matrix(r,c) = num2cell(diff_Macro_Block,[1 2]);
        
        %motion vector
        cell = zeros(8);
        cell(1,1) = i_diff;
        cell(1,2) = j_diff;
        motion_vector(r,c) = num2cell(cell,[1 2]);
        index = index + 1;
    end
end
%% JPEG part
Recieved_Ref_Frame = JPEG(frame1,1);

%current frame diferrence
J_PEG_Input = uint8(cell2mat(difference_matrix))
Recieved_diff_frame = JPEG(J_PEG_Input,1);

%Current frame motion vector
J_PEG_Input = uint8(cell2mat(motion_vector))
Recieved_motion_vector = JPEG(J_PEG_Input,1);


[r2,c2] = size(Recieved_diff_frame) %360*480
rows = 8*ones(1,r2/8);
columns = 8*ones(1,c2/8);
Recieved_diff_frame = mat2cell(double(Recieved_diff_frame),rows,columns)
Recieved_motion_vector = mat2cell(double(Recieved_motion_vector),rows,columns)
%% Reconstructing the frame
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
        temp = cell2mat(Recieved_motion_vector(1,1));
        difference_i = temp(1,1);
        difference_j = temp(1,2);
        Ref_frame_block = RefBlock(r,c,difference_i,difference_j,blockSize,Recieved_Ref_Frame);
        RecievedImage(r,c) = num2cell((Ref_frame_block + cell2mat(RecievedImage(r,c))),[1 2]);
    end
end
Recieved_frame = uint8(cell2mat(RecievedImage))

figure
title('frame before sending')
imshow(frame2)

figure
title('frame after recieving')
imshow(Recieved_frame)
