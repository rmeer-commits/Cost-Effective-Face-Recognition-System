% Step 1: Capture images for "known" and "unknown"
% Ensure your Raspberry Pi Camera is set up correctly

% Create directories for saving images
rafathFolder = 'knownperson';
scamFolder = 'scam';
if ~exist(rafathFolder, 'dir')
    mkdir(rafathFolder);
end
if ~exist(scamFolder, 'dir')
    mkdir(scamFolder);
end

% Initialize Raspberry Pi camera
r = raspi('192.168.137.141', 'jamesbond007', 'hijack513');
cam = cameraboard(r); % Create camera object

% Get the number of existing images in each folder to continue numbering
existingRafathImages = length(dir(fullfile(rafathFolder, '*.jpg')));
existingScamImages = length(dir(fullfile(scamFolder, '*.jpg')));

% Capture 100 images for "Rafath"
disp('Press Enter to start capturing images for Rafath Ali...');
pause; % Wait for user
for i = 1:100
    img = snapshot(cam); % Capture image
    filename = fullfile(rafathFolder, sprintf('rafath_%03d.jpg', existingRafathImages + i));
    imwrite(img, filename); % Save image
    disp(['Captured Rafath image ' num2str(existingRafathImages + i) '/30']);
end

% Capture 50 images for "Scam" (Unknown)
disp('Press Enter to start capturing images for scam...');
pause;
for i = 1:50
    img = snapshot(cam);
    filename = fullfile(scamFolder, sprintf('scam_%03d.jpg', existingScamImages + i));
    imwrite(img, filename);
    disp(['Captured Scam image ' num2str(existingScamImages + i) '/50']);
end

% Capture another 50 images for "Scam"
disp('Press Enter to start capturing another set of images for scam...');
pause;
for i = 1:50
    img = snapshot(cam);
    filename = fullfile(scamFolder, sprintf('scam_%03d.jpg', existingScamImages + 30 + i));
    imwrite(img, filename);
    disp(['Captured Scam image ' num2str(existingScamImages + 100 + i) '/100']);
end