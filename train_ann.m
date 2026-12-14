clc; clear; close all;

%% 🔹 Dataset Yolu
% PetImages klasörü bu dosyayla aynı klasörde olmalı
datasetPath = fullfile(fileparts(mfilename('fullpath')), 'PetImages');

%% 🔹 Görselleri oku ve bozukları filtrele
imds = imageDatastore(datasetPath, ...
    'IncludeSubfolders', true, ...
    'LabelSource', 'foldernames');

validIdx = [];
for i = 1:numel(imds.Files)
    try
        imread(imds.Files{i});
        validIdx(end+1) = i;
    catch
        fprintf('Bozuk dosya atlandı: %s\n', imds.Files{i});
    end
end
imds = subset(imds, validIdx);

%% 🔹 Veri dengesini sağla ve eğitim/test ayır
minCount = min(countEachLabel(imds).Count);
imds = splitEachLabel(imds, minCount, 'randomize');
[imdsTrain, imdsTest] = splitEachLabel(imds, 0.8, 'randomize');

%% 🔹 ANN (Yapay Sinir Ağı) Modeli
modelName = 'ann';
modelFileName = strcat(modelName, '_kedi_kopek_modeli.mat');

if isfile(modelFileName)
    fprintf('\n⚠️  %s daha önce eğitildi, atlanıyor.\n', upper(modelName));
else
    fprintf('\n----- %s ile eğitim başlıyor -----\n', upper(modelName));

    % Görselleri küçült
    inputSize = [64 64];
    imdsTrain.ReadFcn = @(x) imresize(imread(x), inputSize);
    imdsTest.ReadFcn  = @(x) imresize(imread(x), inputSize);

    % Vektörleştir
    XTrain = [];
    for i = 1:length(imdsTrain.Files)
        img = double(readimage(imdsTrain, i));
        if size(img, 3) == 1
            img = repmat(img, [1 1 3]);
        end
        XTrain(:,i) = img(:);
    end

    YTrain = imdsTrain.Labels';
    YTrain = grp2idx(YTrain);
    YTrain = full(ind2vec(YTrain'));

    % Test verisi
    XTest = [];
    for i = 1:length(imdsTest.Files)
        img = double(readimage(imdsTest, i));
        if size(img, 3) == 1
            img = repmat(img, [1 1 3]);
        end
        XTest(:,i) = img(:);
    end
    YTest = imdsTest.Labels';
    YTestNum = grp2idx(YTest);

    % ANN tanımı
    net = patternnet([100 50]);
    net.trainParam.showWindow = true;
    net.trainParam.epochs = 100;
    net.trainParam.goal = 0.01;

    % Eğitim
    net = train(net, XTrain, YTrain);

    % Tahmin ve doğruluk
    outputs = net(XTest);
    [~, predicted] = max(outputs, [], 1);
    % Düzeltme: predicted (1xN) ile YTestNum (Nx1) doğrudan karşılaştırılınca NxN matris oluşuyordu
    % ve dengeli sınıflarda sonuç her zaman tam %50 çıkıyordu. (:) ile ikisi de sütun vektörüne çevrilir.
    accuracy = sum(predicted(:) == YTestNum(:)) / numel(YTestNum) * 100;
    fprintf('%s doğruluk: %.2f %%\n', upper(modelName), accuracy);

    % Modeli kaydet
    save(modelFileName, 'net');

    % CSV'ye ekle (varsa ekle, yoksa oluştur)
    resultsTable = cell2table({upper(modelName), accuracy}, ...
        'VariableNames', {'Model', 'Accuracy'});

    if isfile('model_dogruluklari.csv')
        existing = readtable('model_dogruluklari.csv');
        resultsTable = [existing; resultsTable];
    end

    writetable(resultsTable, 'model_dogruluklari.csv');
end

fprintf('\n✅ ANN modeli eğitildi veya zaten kayıtlı.\n');
