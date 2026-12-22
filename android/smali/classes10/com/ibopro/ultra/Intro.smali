.class public final Lcom/ibopro/ultra/Intro;
.super Landroid/view/View;
.source "Intro.java"

# interfaces
.implements Ljava/lang/Runnable;
.implements Landroid/content/DialogInterface$OnKeyListener;


# static fields
.field private static current:Ljava/lang/ref/WeakReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/ref/WeakReference<",
            "Lcom/ibopro/ultra/Intro;",
            ">;"
        }
    .end annotation
.end field

.field private static shown:Z


# instance fields
.field private final dialog:Landroid/app/Dialog;

.field private final movie:Landroid/graphics/Movie;

.field private start:J


# direct methods
.method private constructor <init>(Landroid/app/Activity;Landroid/graphics/Movie;)V
    .registers 4

    .line 26
    invoke-direct {p0, p1}, Landroid/view/View;-><init>(Landroid/content/Context;)V

    iput-object p2, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    .line 27
    const/4 p2, 0x1

    const/4 v0, 0x0

    invoke-virtual {p0, p2, v0}, Lcom/ibopro/ultra/Intro;->setLayerType(ILandroid/graphics/Paint;)V

    .line 28
    new-instance p2, Landroid/app/Dialog;

    const v0, 0x103000a

    invoke-direct {p2, p1, v0}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    iput-object p2, p0, Lcom/ibopro/ultra/Intro;->dialog:Landroid/app/Dialog;

    .line 29
    invoke-virtual {p2, p0}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    .line 30
    invoke-virtual {p2, p0}, Landroid/app/Dialog;->setOnKeyListener(Landroid/content/DialogInterface$OnKeyListener;)V

    .line 31
    invoke-virtual {p2}, Landroid/app/Dialog;->getWindow()Landroid/view/Window;

    move-result-object p1

    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Landroid/view/Window;->setWindowAnimations(I)V

    .line 32
    invoke-virtual {p2}, Landroid/app/Dialog;->show()V

    .line 33
    new-instance p1, Ljava/lang/ref/WeakReference;

    invoke-direct {p1, p0}, Ljava/lang/ref/WeakReference;-><init>(Ljava/lang/Object;)V

    sput-object p1, Lcom/ibopro/ultra/Intro;->current:Ljava/lang/ref/WeakReference;

    .line 34
    const-wide/16 p1, 0x1c20

    invoke-virtual {p0, p0, p1, p2}, Lcom/ibopro/ultra/Intro;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 35
    return-void
.end method

.method public static close(Landroid/app/Activity;)V
    .registers 3

    .line 14
    sget-object v0, Lcom/ibopro/ultra/Intro;->current:Ljava/lang/ref/WeakReference;

    if-nez v0, :cond_6

    const/4 v0, 0x0

    goto :goto_c

    :cond_6
    invoke-virtual {v0}, Ljava/lang/ref/WeakReference;->get()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/ibopro/ultra/Intro;

    :goto_c
    if-eqz v0, :cond_17

    invoke-virtual {v0}, Lcom/ibopro/ultra/Intro;->getContext()Landroid/content/Context;

    move-result-object v1

    if-ne v1, p0, :cond_17

    invoke-virtual {v0}, Lcom/ibopro/ultra/Intro;->run()V

    :cond_17
    return-void
.end method

.method public static show(Landroid/app/Activity;)V
    .registers 3

    .line 16
    sget-boolean v0, Lcom/ibopro/ultra/Intro;->shown:Z

    if-nez v0, :cond_3d

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-eqz v0, :cond_b

    goto :goto_3d

    .line 17
    :cond_b
    const/4 v0, 0x1

    sput-boolean v0, Lcom/ibopro/ultra/Intro;->shown:Z

    .line 19
    :try_start_e
    invoke-virtual {p0}, Landroid/app/Activity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v0

    const-string v1, "imperium_intro.gif"

    invoke-virtual {v0, v1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v0
    :try_end_18
    .catch Ljava/lang/Exception; {:try_start_e .. :try_end_18} :catch_3a
    .catch Ljava/lang/OutOfMemoryError; {:try_start_e .. :try_end_18} :catch_38

    .line 21
    :try_start_18
    invoke-static {v0}, Landroid/graphics/Movie;->decodeStream(Ljava/io/InputStream;)Landroid/graphics/Movie;

    move-result-object v1
    :try_end_1c
    .catchall {:try_start_18 .. :try_end_1c} :catchall_33

    :try_start_1c
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 22
    if-eqz v1, :cond_3c

    invoke-virtual {v1}, Landroid/graphics/Movie;->width()I

    move-result v0

    if-lez v0, :cond_3c

    invoke-virtual {v1}, Landroid/graphics/Movie;->height()I

    move-result v0

    if-lez v0, :cond_3c

    new-instance v0, Lcom/ibopro/ultra/Intro;

    invoke-direct {v0, p0, v1}, Lcom/ibopro/ultra/Intro;-><init>(Landroid/app/Activity;Landroid/graphics/Movie;)V

    goto :goto_3b

    .line 21
    :catchall_33
    move-exception p0

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    throw p0
    :try_end_38
    .catch Ljava/lang/Exception; {:try_start_1c .. :try_end_38} :catch_3a
    .catch Ljava/lang/OutOfMemoryError; {:try_start_1c .. :try_end_38} :catch_38

    .line 23
    :catch_38
    move-exception p0

    goto :goto_3b

    :catch_3a
    move-exception p0

    :goto_3b
    nop

    .line 24
    :cond_3c
    return-void

    .line 16
    :cond_3d
    :goto_3d
    return-void
.end method


# virtual methods
.method protected onDetachedFromWindow()V
    .registers 1

    .line 53
    invoke-virtual {p0, p0}, Lcom/ibopro/ultra/Intro;->removeCallbacks(Ljava/lang/Runnable;)Z

    invoke-super {p0}, Landroid/view/View;->onDetachedFromWindow()V

    return-void
.end method

.method protected onDraw(Landroid/graphics/Canvas;)V
    .registers 9

    .line 37
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v0

    .line 38
    iget-wide v2, p0, Lcom/ibopro/ultra/Intro;->start:J

    const-wide/16 v4, 0x0

    cmp-long v6, v2, v4

    if-nez v6, :cond_e

    iput-wide v0, p0, Lcom/ibopro/ultra/Intro;->start:J

    .line 39
    :cond_e
    iget-wide v2, p0, Lcom/ibopro/ultra/Intro;->start:J

    sub-long/2addr v0, v2

    long-to-int v1, v0

    .line 40
    const/16 v0, 0x198c

    if-lt v1, v0, :cond_1a

    invoke-virtual {p0, p0}, Lcom/ibopro/ultra/Intro;->post(Ljava/lang/Runnable;)Z

    return-void

    .line 41
    :cond_1a
    const/high16 v0, -0x1000000

    invoke-virtual {p1, v0}, Landroid/graphics/Canvas;->drawColor(I)V

    .line 42
    invoke-virtual {p0}, Lcom/ibopro/ultra/Intro;->getWidth()I

    move-result v0

    int-to-float v0, v0

    iget-object v2, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    invoke-virtual {v2}, Landroid/graphics/Movie;->width()I

    move-result v2

    int-to-float v2, v2

    div-float/2addr v0, v2

    invoke-virtual {p0}, Lcom/ibopro/ultra/Intro;->getHeight()I

    move-result v2

    int-to-float v2, v2

    iget-object v3, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    invoke-virtual {v3}, Landroid/graphics/Movie;->height()I

    move-result v3

    int-to-float v3, v3

    div-float/2addr v2, v3

    invoke-static {v0, v2}, Ljava/lang/Math;->min(FF)F

    move-result v0

    .line 43
    invoke-virtual {p1}, Landroid/graphics/Canvas;->save()I

    invoke-virtual {p0}, Lcom/ibopro/ultra/Intro;->getWidth()I

    move-result v2

    int-to-float v2, v2

    iget-object v3, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    invoke-virtual {v3}, Landroid/graphics/Movie;->width()I

    move-result v3

    int-to-float v3, v3

    mul-float v3, v3, v0

    sub-float/2addr v2, v3

    const/high16 v3, 0x40000000    # 2.0f

    div-float/2addr v2, v3

    invoke-virtual {p0}, Lcom/ibopro/ultra/Intro;->getHeight()I

    move-result v4

    int-to-float v4, v4

    iget-object v5, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    invoke-virtual {v5}, Landroid/graphics/Movie;->height()I

    move-result v5

    int-to-float v5, v5

    mul-float v5, v5, v0

    sub-float/2addr v4, v5

    div-float/2addr v4, v3

    invoke-virtual {p1, v2, v4}, Landroid/graphics/Canvas;->translate(FF)V

    .line 44
    invoke-virtual {p1, v0, v0}, Landroid/graphics/Canvas;->scale(FF)V

    iget-object v0, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    invoke-virtual {v0, v1}, Landroid/graphics/Movie;->setTime(I)Z

    iget-object v0, p0, Lcom/ibopro/ultra/Intro;->movie:Landroid/graphics/Movie;

    const/4 v1, 0x0

    invoke-virtual {v0, p1, v1, v1}, Landroid/graphics/Movie;->draw(Landroid/graphics/Canvas;FF)V

    invoke-virtual {p1}, Landroid/graphics/Canvas;->restore()V

    .line 45
    const-wide/16 v0, 0x28

    invoke-virtual {p0, v0, v1}, Lcom/ibopro/ultra/Intro;->postInvalidateDelayed(J)V

    .line 46
    return-void
.end method

.method public onKey(Landroid/content/DialogInterface;ILandroid/view/KeyEvent;)Z
    .registers 4

    .line 48
    const/16 p1, 0x17

    if-eq p2, p1, :cond_11

    const/16 p1, 0x42

    if-eq p2, p1, :cond_11

    const/4 p1, 0x4

    if-eq p2, p1, :cond_11

    const/16 p1, 0x55

    if-eq p2, p1, :cond_11

    const/4 p1, 0x0

    return p1

    .line 49
    :cond_11
    invoke-virtual {p3}, Landroid/view/KeyEvent;->getAction()I

    move-result p1

    const/4 p2, 0x1

    if-ne p1, p2, :cond_1b

    invoke-virtual {p0}, Lcom/ibopro/ultra/Intro;->run()V

    .line 50
    :cond_1b
    return p2
.end method

.method public run()V
    .registers 2

    .line 52
    iget-object v0, p0, Lcom/ibopro/ultra/Intro;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->isShowing()Z

    move-result v0

    if-eqz v0, :cond_d

    iget-object v0, p0, Lcom/ibopro/ultra/Intro;->dialog:Landroid/app/Dialog;

    invoke-virtual {v0}, Landroid/app/Dialog;->dismiss()V

    :cond_d
    return-void
.end method
