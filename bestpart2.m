% Step 2: Feature Extraction and k-NN Training

rafathFolder = 'C:\Users\Abinesh\Documents\MATLAB\scanner\knownperson';
scamFolder   = 'C:\Users\Abinesh\Documents\MATLAB\scanner\scam';

% Create imageDatastore objects
rafathDatastore = imageDatastore(rafathFolder, 'FileExtensions', {'.jpg'});
scamDatastore   = imageDatastore(scamFolder, 'FileExtensions', {'.jpg'});

% Assign labels
rafathDatastore.Labels = repelem(categorical("Rafath"), numel(rafathDatastore.Files));
scamDatastore.Labels   = repelem(categorical("Scam"), numel(scamDatastore.Files));

% Combine datastores
combinedDatastore = imageDatastore(cat(1, rafathDatastore.Files, scamDatastore.Files));
combinedDatastore.Labels = cat(1, rafathDatastore.Labels, scamDatastore.Labels);

% Custom SURF feature extraction
function [features, featureMetrics] = customSURFFeatureExtractor(img)
    % Convert to grayscale if RGB
    if size(img,3) == 3
        img = rgb2gray(img);
    end
    % Resize to fixed size
    img = imresize(img, [100, 100]);

    % Detect SURF features
    points = detectSURFFeatures(img);

    % Extract features
    [features, ~] = extractFeatures(img, points);

    % Convert to double
    features = full(double(features));

    % Define feature metrics
    featureMetrics = sum(features, 2);
end

% Create Bag-of-Features model
bag = bagOfFeatures(combinedDatastore, 'CustomExtractor', @customSURFFeatureExtractor);

% Extract encodings
allFeatures = encode(bag, combinedDatastore);
allLabels = combinedDatastore.Labels;

% Step 3: Tune k-NN Classifier
kvalues = 1:20;
accuracyScores = zeros(length(kvalues),1);

for i = 1:length(kvalues)
    knnModel = fitcknn(allFeatures, allLabels, 'NumNeighbors', kvalues(i), 'CrossVal', 'on');
    accuracyScores(i) = 1 - kfoldLoss(knnModel);
end

% Best k-value
[~, bestIndex] = max(accuracyScores);
bestK = kvalues(bestIndex);

% Step 4: Train Final Model
knnModel = fitcknn(allFeatures, allLabels, 'NumNeighbors', bestK);

% Save trained model
save('trained_model.mat', 'knnModel', 'bag', 'allFeatures', 'allLabels');