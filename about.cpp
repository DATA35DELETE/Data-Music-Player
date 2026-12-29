#include "about.h"
#include "ui_about.h"

about::about(QWidget *parent)
    : QMainWindow(parent)
    , ui(new Ui::about)
{
    ui->setupUi(this);

#ifdef Q_OS_WIN
    this->setWindowFlags(Qt::WindowType::SubWindow | Qt::WindowType::WindowStaysOnTopHint);
#else
    this->setWindowFlags(Qt::WindowType::SubWindow);
#endif

    close = ui->appClose;
    icon = ui->appIcon;
}

about::~about()
{
    delete ui;
}
