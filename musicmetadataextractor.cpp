#include "musicmetadataextractor.h"

musicMetadataExtractor::musicMetadataExtractor(QString path2)
{
    path = path2;
    musicExs =
    {
        ".opus",
        ".m4a",
        ".mp3",
        ".flac",
        ".wav",
        ".webm",
        ".mka"
    };
}

QString musicMetadataExtractor::getName()
{
    QString temp = QFileInfo(path).fileName();

    for (auto i: musicExs) {
        temp.remove(i);
    }

    return temp;
}

QString musicMetadataExtractor::getFileName()
{
    QString temp = QFileInfo(path).fileName();

    return temp;
}

QString musicMetadataExtractor::getAlbum()
{
    TagLib::FileRef f(TAGLIB_FILENAME(path));

    if (!f.isNull() && f.tag()) {
        QString album = QString(f.tag()->album().toCString(true));

        if(!album.isEmpty())
        {
            return album;
        }
        else
        {
            return QString("Belirtilmemiş");
        }
    }

    return QString("Belirtilmemiş");
}

QStringList musicMetadataExtractor::getArtists(){
    QStringList artistsList;

    TagLib::FileRef f(TAGLIB_FILENAME(path));

    if (!f.isNull() && f.tag()) {
        QString artists = QString(f.tag()->artist().toCString(true));

        if(!artists.isEmpty())
        {
            if(artists.contains(" ,"))
            {
                for (auto iii : artists.split(" ,"))
                {
                    artistsList.append(iii);
                }
            }
            else if(artists.contains(", "))
            {
                for (auto iii : artists.split(", "))
                {
                    artistsList.append(iii);
                }
            }
            else
            {
                artistsList.append(artists);
            }

            return artistsList;
        }
        else
        {
            return QStringList({"Belirtilmemiş"});
        }
    }

    return QStringList({"Belirtilmemiş"});
}

QPixmap musicMetadataExtractor::getIcon()
{
    if(path.endsWith(".mp3"))
    {
        TagLib::MPEG::File file = TagLib::MPEG::File(TAGLIB_FILENAME(path));

        TagLib::ID3v2::Tag* tag = file.ID3v2Tag();
        if (!tag) {
            qDebug() << "Hata: ID3v2 etiketi bulunamadı." << '\n';
            return QPixmap();
        }

        TagLib::ID3v2::FrameList frames = tag->frameList("APIC");
        if (frames.isEmpty()) {
            return QPixmap();
        }
        else
        {

            // 4. İlk resim çerçevesini al (genellikle ön kapaktır)
            auto* picFrame = dynamic_cast<TagLib::ID3v2::AttachedPictureFrame*>(frames.front());
            if (!picFrame) {
                return QPixmap();
            }

            // 5. Görsel verisini al ve dosyaya yaz
            TagLib::ByteVector imageData = picFrame->picture();

            // QFileInfo(i).fileName().replace(".mp3",".jpeg").prepend("../thumbnails/")
            QFile thumbnailsFotoFile("../tempImage2");
            if(thumbnailsFotoFile.open(QFile::OpenModeFlag::WriteOnly))
            {
                thumbnailsFotoFile.write(imageData.data(), imageData.size());
            }
            thumbnailsFotoFile.close();

            QPixmap rd("../tempImage2");

            return rd;
        }
    }
    else if(path.endsWith(".opus"))
    {
        TagLib::Ogg::Opus::File file(TAGLIB_FILENAME(path));

        if (file.isValid() && file.tag()) {
            // Opus files use XiphComment for tags
            TagLib::Ogg::XiphComment *tag = file.tag();
            TagLib::List<TagLib::FLAC::Picture *> pictures = tag->pictureList();

            if (!pictures.isEmpty()) {
                // Grab the first available picture (or filter by pictures[i]->type())
                TagLib::FLAC::Picture *pic = pictures.front();
                TagLib::ByteVector data = pic->data();

                QFile thumbnailsFotoFile("../tempImage2");
                if(thumbnailsFotoFile.open(QFile::OpenModeFlag::WriteOnly))
                {
                    thumbnailsFotoFile.write(data.data(), data.size());
                }
                thumbnailsFotoFile.close();

                QPixmap rd("../tempImage2");

                return rd;
            }
            else
            {
                return QPixmap();
            }
        }
        else
        {
            return QPixmap();
        }
    }
    else if(path.endsWith(".m4a"))
    {
        TagLib::MP4::File file(TAGLIB_FILENAME(path));

        if (file.isValid() && file.tag()) {
            TagLib::MP4::Tag *tag = file.tag();

            // "covr" atomunu kontrol et (Eski TagLib sürümlerinde itemListMap() kullanılır)
            if (tag->contains("covr")) {
                TagLib::MP4::CoverArtList coverList = tag->item("covr").toCoverArtList();

                if (!coverList.isEmpty()) {
                    TagLib::MP4::CoverArt cover = coverList.front();
                    TagLib::ByteVector data = cover.data();

                    QFile thumbnailsFotoFile("../tempImage2");
                    if(thumbnailsFotoFile.open(QFile::OpenModeFlag::WriteOnly))
                    {
                        thumbnailsFotoFile.write(data.data(), data.size());
                    }
                    thumbnailsFotoFile.close();

                    QPixmap rd("../tempImage2");

                    return rd;
                }
                else
                {
                    return QPixmap();
                }
            }
            else
            {
                return QPixmap();
            }
        }
        else
        {
            return QPixmap();
        }
    }
    else if(path.endsWith(".flac"))
    {
        TagLib::FLAC::File file(TAGLIB_FILENAME(path));

        if (!file.isValid()) {
            return QPixmap();
        }

        TagLib::List<TagLib::FLAC::Picture*> picList = file.pictureList();

        if (picList.isEmpty()) {
            return QPixmap();
        }
        else
        {
            TagLib::FLAC::Picture* picture = picList.front();
            TagLib::ByteVector data = picture->data();

            QFile thumbnailsFotoFile("../tempImage2");
            if(thumbnailsFotoFile.open(QFile::OpenModeFlag::WriteOnly))
            {
                thumbnailsFotoFile.write(data.data(), data.size());
            }
            thumbnailsFotoFile.close();

            QPixmap rd("../tempImage2");

            return rd;
        }
    }
    else if(path.endsWith(".mka"))
    {
        TagLib::FileRef f(TAGLIB_FILENAME(path));

        // Matroska (.mka/.mkv) ve diğer formatlardaki gömülü resimleri "PICTURE" anahtarıyla çek
        const auto pictures = f.file()->complexProperties("PICTURE");

        if (!pictures.isEmpty()) {
            // İlk resmi al (genellikle front cover)
            const TagLib::VariantMap &picMap = pictures.front();
            if (picMap.contains("data")) {
                const TagLib::ByteVector imgData = picMap["data"].toByteVector();

                QFile thumbnailsFotoFile("../tempImage2");
                if(thumbnailsFotoFile.open(QFile::OpenModeFlag::WriteOnly))
                {
                    thumbnailsFotoFile.write(imgData.data(), imgData.size());
                }
                thumbnailsFotoFile.close();

                QPixmap rd("../tempImage2");

                return rd;
            }
        }
        else
        {
            return QPixmap();
        }
    }
    else
    {
        return QPixmap();
    }

    return QPixmap();
}
QColor musicMetadataExtractor::getAverageColor()
{
    QPixmap thumbnail = getIcon();

    if(thumbnail.isNull())
    {
        return QColor();
    }
    else
    {
        thumbnail.save("../tempImage4", "JPEG");
        QImageReader rd("../tempImage4");
        rd.setClipRect(QRect((rd.size().width() - rd.size().height()) / 2, 0,rd.size().height(),rd.size().height()));
        rd.setScaledSize(QSize(100, 100));

        QImage littleThumbnail = rd.read();

        qint64 r = 0, g = 0, b = 0;

        for (int xy = 0; xy < 100; ++xy) {
            QColor pixel = QColor(littleThumbnail.pixel(xy,xy));

            r += pixel.red();
            g += pixel.green();
            b += pixel.blue();
        }

        r /= 100;
        g /= 100;
        b /= 100;

        return QColor(r,g,b);
    }

    return QColor();
}
