[🇬🇧 English version](README.md)

# MATLAB ile Kedi-Köpek Sınıflandırma: AlexNet, SqueezeNet ve ANN

Derin Öğrenme dersi projesi (Bitlis Eren Üniversitesi, 2025 bahar). AlexNet ve SqueezeNet ile **transfer öğrenmeyi**, düz bir tam bağlantılı ağ (`patternnet`) ile PetImages kedi-köpek veri setinde karşılaştırır. Ayrıca seçilen bir görseli AlexNet modeliyle sınıflandıran küçük bir MATLAB arayüzü içerir.

MATLAB R2023b, Deep Learning Toolbox ve Image Processing Toolbox. Tüm eğitimler tek CPU üzerinde yapıldı (GPU yok).

## Veri

[PetImages](https://www.microsoft.com/en-us/download/details.aspx?id=54765) (Microsoft kedi-köpek veri seti, iki sınıf: `Cat` ve `Dog`). Veri seti **dahil değil**; indirip `PetImages` klasörünü betiklerin yanına koyun.

Ön işleme:
- okunamayan görseller `imread` ile tespit edilip çıkarıldı
- etiketler klasör adlarından alındı
- sınıflar, her sınıftan aynı sayıda görsel alınarak dengelendi
- rastgele %80 / %20 bölme (`splitEachLabel`, sabit tohum yok)
- gri tonlamalı görseller RGB'ye çevrildi ve yeniden boyutlandırıldı (AlexNet için 227×227, ANN için 64×64)

## Modeller

| Model | Yaklaşım |
|---|---|
| AlexNet | ImageNet ile önceden eğitilmiş, son katmanlar 2 sınıf için değiştirildi (transfer öğrenme) |
| SqueezeNet | ImageNet ile önceden eğitilmiş, son katmanlar 2 sınıf için değiştirildi (transfer öğrenme) |
| ANN | 64×64×3 görseller 12.288 girişli vektöre açıldı, `patternnet([100 50])`, scaled conjugate gradient, cross-entropy |

MATLAB'in eğitim ilerleme pencerelerine göre AlexNet ve SqueezeNet 5 epoch (epoch başına 156, toplam 780 iterasyon) ve sabit 0,0001 öğrenme oranıyla eğitildi.

## Sonuçlar

| Model | Raporlanan doğruluk | Sayı nereden geliyor |
|---|---|---|
| AlexNet | **%96,68** | MATLAB eğitim ilerleme penceresindeki "Validation accuracy" (tek CPU'da yaklaşık 108 dk) |
| SqueezeNet | **%87,23** | aynı (tek CPU'da yaklaşık 175 dk) |
| ANN | %50,00 (**geçersiz**, aşağıya bakın) | değerlendirme hatası |

![AlexNet eğitim ilerlemesi](images/alexnet_training_progress.png)
![SqueezeNet eğitim ilerlemesi](images/squeezenet_training_progress.png)

### ANN'nin %50'si bir ölçüm değil, bir hata

Orijinal değerlendirme satırında `predicted` 1×N bir satır vektörü, test etiketleri ise N×1 bir sütun vektörü; bu yüzden `predicted == YTestNum` her tahmini her etiketle karşılaştırdı (N×N matris). Sınıflar dengeli olduğunda toplamın her elemanı tam N/2 çıkıyor, yani "doğruluk" ağ ne tahmin ederse etsin her zaman tam %50 oluyor. Kaydedilen `model_dogruluklari.csv` bunu gösteriyor: her test görseli için bir tane olmak üzere 4.998 aynı değer (50). Bu depodaki `train_ann.m` düzeltilmiş satırı kullanıyor; yani yukarıdaki sayılar için ANN'nin gerçek doğruluğu **yeniden ölçülmedi**.

### Sınırlılıklar

- AlexNet ve SqueezeNet eğitim betikleri **depoda yok** (yalnızca ANN betiği `train_ann.m` saklanmış), bu yüzden %96,68 ve %87,23 bu depodan yeniden üretilemez. Sayılar, ayrılan %20'lik bölümdeki doğrulama doğruluğunu gösteren eğitim ilerleme pencerelerinden geliyor. Ayrı bir test kümesi kullanılmadı.
- Yalnızca doğruluk değerlendirildi. Karışıklık matrisi, kesinlik, duyarlılık ya da F1 hesaplanmadı.
- Model başına tek çalıştırma var ve rastgele bölme sabit tohumla yapılmadı.
- Arayüz yalnızca AlexNet kullanıyor.

## Dosyalar

```
train_ann.m     ANN'yi eğitir ve değerlendirir (orijinal adı train_all_models.m; yalnızca ANN içeriyor)
model_gui.m     AlexNet ile görsel sınıflandıran MATLAB arayüzü (uifigure)
tahminEt.m      arayüzün kullandığı tahmin fonksiyonu
images/         eğitim ilerleme ekran görüntüleri
```

## Modeller dahil değil

Eğitilmiş ağlar (AlexNet yaklaşık 212 MB, SqueezeNet yaklaşık 3,5 MB, ANN yaklaşık 19 MB) depoda yok. Arayüz için aynı klasörde `alexnet_kedi_kopek_modeli.mat` dosyası (değişken adı `trainedNet`) gerekir.

## Kullanım

1. `PetImages` klasörünü betiklerin yanına koyun.
2. ANN'yi eğitmek için MATLAB'de `train_ann` çalıştırın. `ann_kedi_kopek_modeli.mat` zaten varsa eğitim atlanır.
3. Arayüzü açmak için `model_gui` çalıştırın (AlexNet model dosyası gerekir).

## Yapay zeka kullanımı

Bu dokümantasyonun yazımında yapay zeka asistanlarından yararlanılmıştır.
