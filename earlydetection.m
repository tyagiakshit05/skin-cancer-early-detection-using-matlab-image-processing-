clc;
clear;
close all;

%% Step 1: Load the Image
 [file, path] = uigetfile({'*.jpg;*.png;*.bmp', 'Image Files'}, 'Select a Skin Image');
if isequal(file, 0)
    disp('No file selected. Exiting program.');
    return;
end
imagePath = fullfile(path, file);
originalImage = imread(imagePath);

% Display Original Image
figure;
imshow(originalImage);
title('Original Image');

%% Step 2: Preprocess the Image
% Convert to grayscale if necessary
if size(originalImage, 3) == 3
    grayImage = rgb2gray(originalImage);
else
    grayImage = originalImage;
end

% Apply median filtering to reduce noise
filteredImage = medfilt2(grayImage, [5 5]);

% Display Preprocessed Image
figure;
imshow(filteredImage);
title('Preprocessed Image');

%% Step 3: Image Segmentation (Otsu's Thresholding)
% Convert to binary image using Otsu's method
level = graythresh(filteredImage);
binaryImage = imbinarize(filteredImage, level);

% Invert the binary image (if needed)
binaryImage = ~binaryImage;

% Fill holes in the binary image
filledImage = imfill(binaryImage, 'holes');

% Remove small objects (noise)
cleanedImage = bwareaopen(filledImage, 50);

% Display Segmented Image
figure;
imshow(cleanedImage);
title('Segmented Lesion');

%% Step 4: Feature Extraction
% Extract region properties
stats = regionprops(cleanedImage, 'Area', 'Perimeter', 'Eccentricity', 'Solidity', 'Centroid');

% Compute additional features
if ~isempty(stats)
    lesionArea = stats.Area;
    lesionPerimeter = stats.Perimeter;
    eccentricity = stats.Eccentricity;
    solidity = stats.Solidity;

    fprintf('Lesion Features:\n');
    fprintf('Area: %.2f pixels\n', lesionArea);
    fprintf('Perimeter: %.2f pixels\n', lesionPerimeter);
    fprintf('Eccentricity: %.2f\n', eccentricity);
    fprintf('Solidity: %.2f\n', solidity);
else
    warning('No lesion detected.');
    return;
end

%% Step 5: Visualize the Results
% Overlay centroid on original image
figure;
imshow(originalImage);
hold on;

if ~isempty(stats)
    centroid = stats(1).Centroid;   % Correct indexing
    plot (centroid(1), centroid(2), 'r*', 'MarkerSize', 10);
    title('Detected Lesion with Centroid');
else
    title('No Lesion Detected');
end
hold off;

% Plot feature bar graph

features = [lesionArea, lesionPerimeter, eccentricity, solidity];
featureNames = {'Area', 'Perimeter', 'Eccentricity', 'Solidity'};

figure;
bar(features);

set(gca, 'XTick', 1:numel(featureNames));
set(gca, 'XTickLabel', featureNames);

title('Lesion Features');
ylabel('Value');
xlabel('Feature');
grid on;

disp('Skin cancer detection completed successfully.');

%% Step 7: Simple Classification Based on Features
% Define risk thresholds (These values need fine-tuning based on medical data)
cancerRisk = 'Low Risk (Likely Benign)';

if eccentricity > 0.7 && solidity < 0.8 && lesionArea > 500
    cancerRisk = 'High Risk (Possible Malignant)';
elseif eccentricity > 0.6 || lesionArea > 300
    cancerRisk = 'Moderate Risk (Needs Further Checkup)';
end

% Display classification result
fprintf('Cancer Risk Level: %s\n', cancerRisk);

% Show result on image
figure;
imshow(originalImage);
hold on;
plot(centroid(1), centroid(2), 'r*', 'MarkerSize', 10);
title(['Detected Lesion - ', cancerRisk]);
hold off;