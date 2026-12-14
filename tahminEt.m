function tahminEt(fig)
[file, path] = uigetfile({'*.jpg;*.png'}, 'Bir görsel seçin');
if isequal(file, 0)
    return;
end

imagePath = fullfile(path, file);

% Görseli göster
fig.UserData.ax.ImageSource = imagePath;

% Modeli yükle
load('alexnet_kedi_kopek_modeli.mat', 'trainedNet');

% Görseli hazırla
img = imread(imagePath);
img = imresize(img, [227 227]);
if size(img, 3) == 1
    img = repmat(img, [1 1 3]);
end
img = double(img);

% Sınıflandır
label = classify(trainedNet, img);

% Sonucu yazdır
fig.UserData.lbl.Text = ['Tahmin: ', char(label)];
end
