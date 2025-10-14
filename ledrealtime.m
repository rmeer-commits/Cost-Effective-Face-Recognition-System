% Step 5: Real-Time Classification with Camera

% Load trained model
load('trained_model.mat', 'knnModel', 'bag');

% Initialize Raspberry Pi and Camera
r = raspi('192.168.137.141', 'jamesbond007', 'hijack513');
cam = cameraboard(r);

% Setup GPIO pin for LED
ledPin = 17;
configurePin(r, ledPin, 'DigitalOutput');
writeDigitalPin(r, ledPin, 0);

disp('Real-time detection started. Press Ctrl+C to stop.');

% Real-time loop
while true
    % Capture frame
    img = snapshot(cam);

    % Convert to grayscale if RGB
    if size(img,3) == 3
        img = rgb2gray(img);
    end

    % Resize to 100x100
    img = imresize(img, [100, 100]);

    % Extract features
    imgFeatures = encode(bag, img);

    % Predict label
    predictedLabel = predict(knnModel, imgFeatures);

    % Control LED
    if predictedLabel == "Rafath"
        disp('Person detected: known');
        writeDigitalPin(r, ledPin, 0); % LED OFF
    else
        disp('Person detected: unknown');
        writeDigitalPin(r, ledPin, 1); % LED ON
    end

    pause(0.5); % Brief delay
end