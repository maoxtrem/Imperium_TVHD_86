.class public final Lcom/ibopro/ultra/Recovery;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field owner:Lcom/ibopro/ultra/MainActivity;

.field player:Lcom/google/android/exoplayer2/Player;

.field ready:Z

.field view:Lcom/google/android/exoplayer2/ui/StyledPlayerView;


# direct methods
.method public constructor <init>(Lcom/ibopro/ultra/MainActivity;)V
    .registers 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/Recovery;->owner:Lcom/ibopro/ultra/MainActivity;

    return-void
.end method

.method private notifyPage(Ljava/lang/String;)V
    .registers 4

    iget-object v0, p0, Lcom/ibopro/ultra/Recovery;->owner:Lcom/ibopro/ultra/MainActivity;

    iget-object v0, v0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const/4 v1, 0x0

    invoke-virtual {v0, p1, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method


# virtual methods
.method public close()V
    .registers 5

    const/4 v3, 0x0

    iget-object v0, p0, Lcom/ibopro/ultra/Recovery;->view:Lcom/google/android/exoplayer2/ui/StyledPlayerView;

    if-eqz v0, :cond_14

    invoke-virtual {v0, p0}, Landroid/view/View;->removeCallbacks(Ljava/lang/Runnable;)Z

    iget-object v1, p0, Lcom/ibopro/ultra/Recovery;->owner:Lcom/ibopro/ultra/MainActivity;

    iget-object v2, v1, Lcom/ibopro/ultra/MainActivity;->frame:Landroid/widget/FrameLayout;

    invoke-virtual {v2, v0}, Landroid/view/ViewGroup;->removeView(Landroid/view/View;)V

    iget-object v1, v1, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v1}, Landroid/view/View;->requestFocus()Z

    :cond_14
    iget-object v0, p0, Lcom/ibopro/ultra/Recovery;->player:Lcom/google/android/exoplayer2/Player;

    iput-object v3, p0, Lcom/ibopro/ultra/Recovery;->player:Lcom/google/android/exoplayer2/Player;

    if-eqz v0, :cond_1d

    invoke-interface {v0}, Lcom/google/android/exoplayer2/Player;->release()V

    :cond_1d
    return-void
.end method

.method public run()V
    .registers 6

    iget-object v0, p0, Lcom/ibopro/ultra/Recovery;->player:Lcom/google/android/exoplayer2/Player;

    if-eqz v0, :cond_46

    invoke-interface {v0}, Lcom/google/android/exoplayer2/Player;->getPlayerError()Lcom/google/android/exoplayer2/PlaybackException;

    move-result-object v1

    if-eqz v1, :cond_23

    iget v1, v1, Lcom/google/android/exoplayer2/PlaybackException;->errorCode:I

    new-instance v2, Ljava/lang/StringBuilder;

    const-string v3, "window.recoveryEvent("

    invoke-direct {v2, v3}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v3, ")"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/Recovery;->notifyPage(Ljava/lang/String;)V

    return-void

    :cond_23
    invoke-interface {v0}, Lcom/google/android/exoplayer2/Player;->getPlaybackState()I

    move-result v1

    const/4 v2, 0x4

    if-ne v1, v2, :cond_30

    const-string v2, "window.recoveryEvent(4)"

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/Recovery;->notifyPage(Ljava/lang/String;)V

    return-void

    :cond_30
    const/4 v2, 0x3

    if-ne v1, v2, :cond_3f

    iget-boolean v3, p0, Lcom/ibopro/ultra/Recovery;->ready:Z

    if-nez v3, :cond_3f

    const/4 v3, 0x1

    iput-boolean v3, p0, Lcom/ibopro/ultra/Recovery;->ready:Z

    const-string v2, "window.recoveryEvent(3)"

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/Recovery;->notifyPage(Ljava/lang/String;)V

    :cond_3f
    iget-object v0, p0, Lcom/ibopro/ultra/Recovery;->view:Lcom/google/android/exoplayer2/ui/StyledPlayerView;

    const-wide/16 v1, 0x15e

    invoke-virtual {v0, p0, v1, v2}, Landroid/view/View;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_46
    return-void
.end method

.method public start(Ljava/lang/String;)V
    .registers 8

    :try_start_0
    iget-object v0, p0, Lcom/ibopro/ultra/Recovery;->owner:Lcom/ibopro/ultra/MainActivity;

    new-instance v1, Lcom/google/android/exoplayer2/ExoPlayer$Builder;

    invoke-direct {v1, v0}, Lcom/google/android/exoplayer2/ExoPlayer$Builder;-><init>(Landroid/content/Context;)V

    invoke-virtual {v1}, Lcom/google/android/exoplayer2/ExoPlayer$Builder;->build()Lcom/google/android/exoplayer2/ExoPlayer;

    move-result-object v1

    iput-object v1, p0, Lcom/ibopro/ultra/Recovery;->player:Lcom/google/android/exoplayer2/Player;

    new-instance v2, Lcom/google/android/exoplayer2/ui/StyledPlayerView;

    invoke-direct {v2, v0}, Lcom/google/android/exoplayer2/ui/StyledPlayerView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/Recovery;->view:Lcom/google/android/exoplayer2/ui/StyledPlayerView;

    const v3, -0x1000000

    invoke-virtual {v2, v3}, Landroid/view/View;->setBackgroundColor(I)V

    iget-object v4, v0, Lcom/ibopro/ultra/MainActivity;->frame:Landroid/widget/FrameLayout;

    const/4 v3, -0x1

    invoke-virtual {v4, v2, v3, v3}, Landroid/view/ViewGroup;->addView(Landroid/view/View;II)V

    invoke-virtual {v2, v1}, Lcom/google/android/exoplayer2/ui/StyledPlayerView;->setPlayer(Lcom/google/android/exoplayer2/Player;)V

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Lcom/google/android/exoplayer2/ui/StyledPlayerView;->setShowSubtitleButton(Z)V

    invoke-virtual {v2, v3}, Lcom/google/android/exoplayer2/ui/StyledPlayerView;->setShowFastForwardButton(Z)V

    invoke-virtual {v2, v3}, Lcom/google/android/exoplayer2/ui/StyledPlayerView;->setShowRewindButton(Z)V

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v2}, Landroid/view/View;->requestFocus()Z

    invoke-static {p1}, Lcom/google/android/exoplayer2/MediaItem;->fromUri(Ljava/lang/String;)Lcom/google/android/exoplayer2/MediaItem;

    move-result-object v3

    invoke-interface {v1, v3}, Lcom/google/android/exoplayer2/Player;->setMediaItem(Lcom/google/android/exoplayer2/MediaItem;)V

    invoke-interface {v1}, Lcom/google/android/exoplayer2/Player;->prepare()V

    invoke-interface {v1}, Lcom/google/android/exoplayer2/Player;->play()V

    invoke-virtual {p0}, Lcom/ibopro/ultra/Recovery;->run()V
    :try_end_44
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_44} :catch_45

    return-void

    :catch_45
    move-exception v0

    const-string v1, "window.recoveryEvent(-1)"

    invoke-direct {p0, v1}, Lcom/ibopro/ultra/Recovery;->notifyPage(Ljava/lang/String;)V

    return-void
.end method
