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

QString musicMetadataExtractor::getAlbum()
{
    TagLib::FileRef f(TAGLIB_FILENAME(i));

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

    TagLib::FileRef f(TAGLIB_FILENAME(i));

    if (!f.isNull() && f.tag()) {
        QString artists = QString(f.tag()->artist().toCString(true));

        if(!album.isEmpty())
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

            QImageReader rd("../tempImage2");
            rd.setClipRect(QRect((rd.size().width() - rd.size().height()) / 2, 0,rd.size().height(),rd.size().height()));
            rd.setScaledSize(QSize(200,200));

            QImage imageRead = rd.read();

            QPixmap yuvarlak(imageRead.size());
            yuvarlak.fill(Qt::transparent);

            QPainter cizici(&yuvarlak);
            cizici.setRenderHints(QPainter::Antialiasing | QPainter::SmoothPixmapTransform);

            QPainterPath ciziciPath;
            ciziciPath.addRoundedRect(yuvarlak.rect(), 40, 40);

            cizici.setClipPath(ciziciPath);
            cizici.drawPixmap(0,0, QPixmap::fromImage(imageRead));

            return yuvarlak;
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

                QImageReader rd("../tempImage2");
                rd.setClipRect(QRect((rd.size().width() - rd.size().height()) / 2, 0,rd.size().height(),rd.size().height()));
                rd.setScaledSize(QSize(200,200));

                QImage readBoku = rd.read();

                QPixmap yuvarlak(readBoku.size());
                yuvarlak.fill(Qt::transparent);

                QPainter cizici(&yuvarlak);
                cizici.setRenderHints(QPainter::Antialiasing | QPainter::SmoothPixmapTransform);

                QPainterPath ciziciPath;
                ciziciPath.addRoundedRect(yuvarlak.rect(), 40, 40);

                cizici.setClipPath(ciziciPath);
                cizici.drawPixmap(0,0, QPixmap::fromImage(readBoku));

                return yuvarlak;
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

                    QImageReader rd("../tempImage2");
                    rd.setClipRect(QRect((rd.size().width() - rd.size().height()) / 2, 0,rd.size().height(),rd.size().height()));
                    rd.setScaledSize(QSize(200,200));

                    QImage readBoku = rd.read();

                    QPixmap yuvarlak(readBoku.size());
                    yuvarlak.fill(Qt::transparent);

                    QPainter cizici(&yuvarlak);
                    cizici.setRenderHints(QPainter::Antialiasing | QPainter::SmoothPixmapTransform);

                    QPainterPath ciziciPath;
                    ciziciPath.addRoundedRect(yuvarlak.rect(), 40, 40);

                    cizici.setClipPath(ciziciPath);
                    cizici.drawPixmap(0,0, QPixmap::fromImage(readBoku));

                    return yuvarlak;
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

            QImageReader rd("../tempImage2");
            rd.setClipRect(QRect((rd.size().width() - rd.size().height()) / 2, 0,rd.size().height(),rd.size().height()));
            rd.setScaledSize(QSize(200,200));

            QImage readBoku = rd.read();

            QPixmap yuvarlak(readBoku.size());
            yuvarlak.fill(Qt::transparent);

            QPainter cizici(&yuvarlak);
            cizici.setRenderHints(QPainter::Antialiasing | QPainter::SmoothPixmapTransform);

            QPainterPath ciziciPath;
            ciziciPath.addRoundedRect(yuvarlak.rect(), 40, 40);

            cizici.setClipPath(ciziciPath);
            cizici.drawPixmap(0,0, QPixmap::fromImage(readBoku));

            return yuvarlak;
        }
    }
    else
    {
        return QPixmap();
    }

}