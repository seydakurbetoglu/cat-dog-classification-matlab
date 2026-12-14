function model_gui
% GUI penceresi
fig = uifigure('Name','AlexNet ile Sınıflandırma','Position',[100 100 500 400]);

% Görsel yükleme butonu
btn = uibutton(fig, 'push', 'Text', 'Görsel Yükle ve Tahmin Et', ...
    'Position', [150 300 200 40], ...
    'ButtonPushedFcn', @(btn,event) tahminEt(fig));

% Tahmin sonucu etiketi
lbl = uilabel(fig,...
    'Position', [100 200 300 40], ...
    'Text', 'Tahmin: ...', ...
    'FontSize', 16,...
    'HorizontalAlignment', 'center');

% Görsel eksen
ax = uiimage(fig,...
    'Position',[150 60 200 120]);

% Referansları sakla
fig.UserData.lbl = lbl;
fig.UserData.ax = ax;
end
