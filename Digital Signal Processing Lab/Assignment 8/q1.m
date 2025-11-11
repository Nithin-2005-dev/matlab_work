RGB = imread('sinchan.jpeg');
subplot(1,2,1);
imshow(RGB) 
I = rgb2gray(RGB);
subplot(1,2,2)
imshow(I)
%%
pout = imread("Doreamon.jpeg"); 
pout_gray=rgb2gray(pout);
pout_imadjust = imadjust(pout_gray); 
pout_histeq = histeq(pout_gray); 
pout_adapthisteq = adapthisteq(pout_gray); 
montage({pout,pout_imadjust,pout_histeq,pout_adapthisteq},"Size",[1 4])
title("Original Image and Enhanced Images using imadjust, histeq, and adapthisteq")
%%
I = imread('spiderman.jpeg');
imshow(I)
I1=rgb2gray(I);
BW1 = edge(I1,'sobel');
BW2 = edge(I1,'canny');
BW3= edge(I1,'Prewitt');
tiledlayout(1,4)
nexttile
imshow(I);
title('Original image')
nexttile
imshow(BW1)
title('Sobel Filter')
nexttile
imshow(BW2)
title('Canny Filter')
nexttile
imshow(BW3)
title('Pretwitt Filter')

%%
% Step 1: Read the image
img = imread('ben.jpeg');   % Replace with your file name

% Step 2: Convert to grayscale if it’s a color image
if size(img, 3) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end

% Step 3: Display the original image and its histogram
figure;
subplot(2,2,1);
imshow(img_gray);
title('Original Image');

subplot(2,2,2);
imhist(img_gray);
title('Histogram of Original Image');

% Step 4: Apply histogram equalization
img_eq = histeq(img_gray);

% Step 5: Display the enhanced image and its histogram
subplot(2,2,3);
imshow(img_eq);
title('Histogram Equalized Image');

subplot(2,2,4);
imhist(img_eq);
title('Histogram after Equalization');
