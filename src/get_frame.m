
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%% Video (RGB) %%%%%%%% --> Take a frame RGB --> convert it to GREY 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%


function  gray = get_frame(video,fame_number)
    Frame = read(video,fame_number);
    gray = rgb2gray(Frame);
end
