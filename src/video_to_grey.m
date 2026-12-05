video  = VideoReader("Trial.mp4");  
  folder = pwd; 
video_final = VideoWriter('Trial_Grey_real','MPEG-4'); % Create the video object.
video_final.FrameRate = video.FrameRate;
open(video_final); % Open the file for writing  
for i = 1: video.NumFrames
    Recieved_frame = get_frame(video,i)
    writeVideo(video_final,Recieved_frame); % Write the image to file.
end
close(video_final)
