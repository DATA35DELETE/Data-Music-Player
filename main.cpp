#include "mainwindow.h"

#include <QApplication>

int main(int argc, char *argv[])
{
    QLoggingCategory::setFilterRules("qt.multimedia.*=false");

    QApplication a(argc, argv);
    a.setQuitOnLastWindowClosed(false);

    MainWindow w;
    //w.show();
    return QApplication::exec();
}
