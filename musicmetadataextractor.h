#ifndef MUSICMETADATAEXTRACTOR_H
#define MUSICMETADATAEXTRACTOR_H

#include <QFile>
#include <QString>
#include <QStringList>
#include <QFileInfo>
#include <QImage>
#include <QPixmap>
#include <QImageReader>
#include <QPainter>
#include <QPainterPath>
#include <QRgb>

#include <mpegfile.h>
#include <id3v2tag.h>
#include <attachedpictureframe.h>
#include <opusfile.h>
#include <xiphcomment.h>
#include <flacpicture.h>
#include <mp4file.h>
#include <mp4tag.h>
#include <mp4coverart.h>
#include <flacfile.h>
#include <fileref.h>
#include <tag.h>
#include <tpropertymap.h>
#include <wavfile.h>
#include <unsynchronizedlyricsframe.h>

#ifdef WIN32

#define fileSeparator "\\"
#define ffmpegVersionNumber "ffmpeg-master-latest-win64-gpl-shared"
#define TAGLIB_FILENAME(path) ((path).toStdWString().c_str())

#else

#define fileSeparator "/"
#define TAGLIB_FILENAME(path) ((path).toUtf8().constData())

#endif

class musicMetadataExtractor
{
private:
    QString path;
    QStringList musicExs;

public:
    musicMetadataExtractor(QString);

    QString getName();
    QString getFileName();
    QString getAlbum();
    QStringList getArtists();
    QPixmap getIcon();
    QColor getAverageColor();
};

#endif // MUSICMETADATAEXTRACTOR_H
