#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QShortcut>
#include <QKeySequence>
#include <QDir>
#include <QFile>
#include <QStandardPaths>
#include <QImageReader>
#include <QListWidgetItem>
#include <QHBoxLayout>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QPainter>
#include <QPainterPath>
#include <QMediaMetaData>
#include <QtConcurrent>
#include <QSettings>
#include <QFileDialog>
#include <QMessageBox>
#include <QNetworkAccessManager>
#include <QDesktopServices>
#include <QDialog>
#include <QKeySequence>
#include <QAudioDevice>
#include <QMediaDevices>
#include <QCheckBox>
#include <QUdpSocket>
#include <QScroller>
#include <QNetworkInterface>
#include <QHostAddress>
#include <QLayout>
#include <QLayoutItem>
#include <QSystemTrayIcon>
#include <QCloseEvent>
#include <QWidgetAction>

#include <qhotkey.h>
#include <nlohmann/json.hpp>

#include "musiccard.h"
#include "musicremove.h"
#include "playlistadd.h"
#include "about.h"
#include "mprisplayer.h"
#include "musicmetadataextractor.h"

#include <cstdio>

#define VERSION "1.4v"

#ifdef WIN32

#define fileSeparator "\\"
#define ffmpegVersionNumber "ffmpeg-master-latest-win64-gpl-shared"
#define TAGLIB_FILENAME(path) ((path).toStdWString().c_str())

#else

#define fileSeparator "/"
#define TAGLIB_FILENAME(path) ((path).toUtf8().constData())

#endif

QT_BEGIN_NAMESPACE
namespace Ui {
class MainWindow;
}
QT_END_NAMESPACE

class settings_ctx{
public:
    int theme;
    QStringList musicsFolders;
    bool isInstallStartupThemes;
    QString downloadDir;
    bool isNetAPI_Startup;
};

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    QNetworkAccessManager *mngr;
    QNetworkAccessManager *spotifyToYoutubeMngr;
    QUdpSocket *netAPI;

    explicit MainWindow(QWidget *parent = nullptr);
    ~MainWindow() override;

    void iconsUpdate();
    void connectors();
    void musicsRead();
    void playlistsRead();
    void albumsRead();
    void artistRead();
    void readPlaylist(QString);
    void allMusicRead();

    void readFaw();
    void writeFaw();

    void nextMusic(bool);

    void settingsLoad();
    void settingsSave();

    void medyaIndirme(QString);
    QString spotifyUrlToYoutube(QString);

    bool ffmpegControl();
    bool ytDlpControl();
    bool nodeJsControl();

    void musicDownloadControl();

    void loadChangelog();

    void resizeEvent(QResizeEvent*) override;
    void closeEvent(QCloseEvent *event) override;

    void musicZipper(QStringList);
    void musicUnzipper();

    void initNetAPI();

    void isCurrentVersion();

    void initTraySystem();

    Ui::MainWindow *ui;
    musicCard *card;
    musicremove *remove;
    playlistadd *playlistAdd;
    about *aboutWin;

public slots:
    void player_mediaStatusChanged(QMediaPlayer::MediaStatus);
    void player_positionChanged(qint64);
    void player_playingChanged(QMediaPlayer::PlaybackState);

    void musicControl_clicked();
    void musicsVolumeButton_clicked();
    void musicVolume_actionTriggered(int);
    void musicMod_clicked();

    void musicProgress_sliderMoved(int);
    void musicProgress_actionTriggered(int);

    void settingsSave_clicked();
    void musicsPathAddingButton_clicked();

    void ytDlpDownload_clicked();
    void ytDlpUpdate_clicked();

    void ffmpegDownload_clicked();

    void nodeJs_Download();

    void netAPI_readyRead();

    QString getIP();

    //void ayarlariKaydet_clicked();

private:
    QSystemTrayIcon *tray;
    QMenu *trayMenu;

    MprisPlayer *mpris;

    settings_ctx *stt_ctx;
};

#endif // MAINWINDOW_H
