#!/bin/bash

dizin=$PWD

while true
do
    echo
    echo "===== DOSYA ARAMA ====="
    echo "Arama dizini: $dizin"
    echo "1) Dizin adına göre ara"
    echo "2) Uzantıya göre ara"
    echo "3) Dosya adına göre ara"
    echo "4) Boyuta göre ara"
    echo "5) Dosya içinde kelime ara"
    echo "6) Arama dizinini değiştir"
    echo "0) Çıkış"
    read -r -p "Seçiminiz: " secim || break

    case $secim in
        1)
            read -r -p "Dizin adı: " ad || break
            if [ -z "$ad" ]; then
                echo "Dizin adı boş olamaz."
                continue
            fi
            find "$dizin" -mindepth 1 -type d -iname "*$ad*"
            ;;
        2)
            read -r -p "Dosya uzantısı (örnek: txt): " uzanti || break
            uzanti=${uzanti#.}
            if [ -z "$uzanti" ]; then
                echo "Uzantı boş olamaz."
                continue
            fi
            find "$dizin" -type f -iname "*.$uzanti"
            ;;
        3)
            read -r -p "Dosya adının tamamı veya bir kısmı: " ad || break
            if [ -z "$ad" ]; then
                echo "Dosya adı boş olamaz."
                continue
            fi
            find "$dizin" -type f -iname "*$ad*"
            ;;
        4)
            read -r -p "Dosya boyutu: " boyut || break
            if ! [[ $boyut =~ ^[0-9]{1,9}$ ]]; then
                echo "En fazla 9 basamaklı bir tam sayı girin."
                continue
            fi

            read -r -p "Birim (1: Bayt, 2: KB, 3: MB): " birim || break
            case $birim in
                1) bayt=$((10#$boyut)) ;;
                2) bayt=$((10#$boyut * 1024)) ;;
                3) bayt=$((10#$boyut * 1024 * 1024)) ;;
                *) echo "Geçersiz birim."; continue ;;
            esac

            read -r -p "1) Küçük  2) Eşit  3) Büyük: " islem || break
            case $islem in
                1) find "$dizin" -type f -size "-${bayt}c" ;;
                2) find "$dizin" -type f -size "${bayt}c" ;;
                3) find "$dizin" -type f -size "+${bayt}c" ;;
                *) echo "Geçersiz karşılaştırma." ;;
            esac
            ;;
        5)
            read -r -p "Aranacak kelime: " kelime || break
            if [ -z "$kelime" ]; then
                echo "Kelime boş olamaz."
                continue
            fi
            grep -rilIF -- "$kelime" "$dizin"
            if [ $? -eq 1 ]; then
                echo "Kelime bulunamadı."
            fi
            ;;
        6)
            read -r -p "Yeni dizin yolu: " yeni || break
            if [ -d "$yeni" ] && [ -r "$yeni" ] && [ -x "$yeni" ]; then
                dizin=$(cd -- "$yeni" && pwd -P)
            else
                echo "Dizin bulunamadı veya erişim izni yok."
            fi
            ;;
        0)
            echo "Program kapatıldı."
            break
            ;;
        *)
            echo "Geçersiz seçim. 0 ile 6 arasında bir sayı girin."
            ;;
    esac
done
