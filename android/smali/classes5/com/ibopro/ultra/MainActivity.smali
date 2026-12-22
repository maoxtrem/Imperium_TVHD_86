.class public Lcom/ibopro/ultra/MainActivity;
.super Landroid/app/Activity;

# interfaces
.implements Landroid/media/MediaPlayer$OnErrorListener;
.implements Landroid/view/View$OnClickListener;
.implements Ljava/lang/Runnable;


# instance fields
.field public buffer:Ljava/util/concurrent/ArrayBlockingQueue;

.field private catalogAddress:Ljava/lang/String;

.field public commandId:I

.field public controller:Landroid/widget/MediaController;

.field private volatile demoReader:Lcom/ibopro/ultra/DemoReader;

.field public destination:Ljava/lang/String;

.field public fetcher:Lcom/ibopro/ultra/Highlights;

.field public frame:Landroid/widget/FrameLayout;

.field public input:Ljava/io/Reader;

.field public media:Ljava/lang/String;

.field private options:Lcom/ibopro/ultra/PlayerOptions;

.field private playbackMode:I

.field private recovery:Lcom/ibopro/ultra/Recovery;

.field public section:I

.field public source:Ljava/lang/String;

.field public video:Landroid/widget/VideoView;

.field public web:Landroid/webkit/WebView;


# direct methods
.method public constructor <init>()V
    .registers 1

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    return-void
.end method

.method private isDemoScreen()Z
    .registers 3

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->destination:Ljava/lang/String;

    if-eqz v0, :cond_b

    const-string v1, "\"kind\":\"demo\""

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    return v0

    :cond_b
    const/4 v0, 0x0

    return v0
.end method

.method private notifyPlaybackView(Ljava/lang/String;)V
    .registers 4

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    if-eqz v0, :cond_8

    const/4 v1, 0x0

    invoke-virtual {v0, p1, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    :cond_8
    return-void
.end method

.method private openCatalog(Ljava/net/URL;)Ljava/io/InputStream;
    .registers 9

    const/4 v0, 0x0

    const/4 v1, 0x6

    :goto_2
    invoke-virtual {p1}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v2

    const-string v3, "http"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_16

    const-string v3, "https"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_68

    :cond_16
    invoke-virtual {p1}, Ljava/net/URL;->getUserInfo()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_68

    invoke-virtual {p1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v2

    check-cast v2, Ljava/net/HttpURLConnection;

    invoke-virtual {v2, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    invoke-virtual {v2, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const v3, 0x3a98

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const v3, 0x7530

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v3, "User-Agent"

    const-string v4, "Imperium TVHD/70"

    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v3

    const/16 v4, 0x12c

    if-lt v3, v4, :cond_5d

    const/16 v4, 0x190

    if-ge v3, v4, :cond_5d

    const-string v3, "Location"

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    if-eqz v3, :cond_68

    add-int/lit8 v1, v1, -0x1

    if-lez v1, :cond_68

    new-instance v4, Ljava/net/URL;

    invoke-direct {v4, p1, v3}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    move-object p1, v4

    goto :goto_2

    :cond_5d
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v3

    invoke-virtual {p1}, Ljava/net/URL;->toExternalForm()Ljava/lang/String;

    move-result-object v4

    iput-object v4, p0, Lcom/ibopro/ultra/MainActivity;->catalogAddress:Ljava/lang/String;

    return-object v3

    :cond_68
    new-instance v2, Ljava/io/IOException;

    const-string v3, "Invalid catalog redirect"

    invoke-direct {v2, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v2
.end method

.method private releaseRecovery()V
    .registers 3

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->recovery:Lcom/ibopro/ultra/Recovery;

    if-eqz v0, :cond_a

    const/4 v1, 0x0

    iput-object v1, p0, Lcom/ibopro/ultra/MainActivity;->recovery:Lcom/ibopro/ultra/Recovery;

    invoke-virtual {v0}, Lcom/ibopro/ultra/Recovery;->close()V

    :cond_a
    return-void
.end method

.method private resetOptions()V
    .registers 2

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->options:Lcom/ibopro/ultra/PlayerOptions;

    if-eqz v0, :cond_7

    invoke-virtual {v0}, Lcom/ibopro/ultra/PlayerOptions;->reset()V

    :cond_7
    return-void
.end method


# virtual methods
.method public applyPlaybackCommand(Ljava/lang/String;I)V
    .registers 7

    invoke-virtual {p0}, Landroid/app/Activity;->isFinishing()Z

    move-result v0

    if-nez v0, :cond_47

    const/4 v0, 0x1

    if-ne p2, v0, :cond_1d

    iget v1, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    if-ne v1, v0, :cond_1d

    if-eqz p1, :cond_1d

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->media:Ljava/lang/String;

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1d

    const/4 p2, 0x6

    const-string v0, "window.nativePlaybackView && window.nativePlaybackView(true)"

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    :cond_1d
    const/16 v0, 0x1e

    if-ne p2, v0, :cond_32

    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->releaseRecovery()V

    const/4 v0, 0x0

    iput v0, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    new-instance v0, Lcom/ibopro/ultra/Recovery;

    invoke-direct {v0, p0}, Lcom/ibopro/ultra/Recovery;-><init>(Lcom/ibopro/ultra/MainActivity;)V

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->recovery:Lcom/ibopro/ultra/Recovery;

    invoke-virtual {v0, p1}, Lcom/ibopro/ultra/Recovery;->start(Ljava/lang/String;)V

    return-void

    :cond_32
    const/4 v0, 0x3

    if-gt p2, v0, :cond_38

    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->releaseRecovery()V

    :cond_38
    if-eqz p1, :cond_42

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_42

    iput-object p1, p0, Lcom/ibopro/ultra/MainActivity;->media:Ljava/lang/String;

    :cond_42
    iput p2, p0, Lcom/ibopro/ultra/MainActivity;->commandId:I

    invoke-virtual {p0}, Lcom/ibopro/ultra/MainActivity;->run()V

    :cond_47
    return-void
.end method

.method public cancelRead()V
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->fetcher:Lcom/ibopro/ultra/Highlights;

    if-eqz v0, :cond_c

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->fetcher:Lcom/ibopro/ultra/Highlights;

    :cond_c
    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->demoReader:Lcom/ibopro/ultra/DemoReader;

    if-eqz v0, :cond_18

    invoke-virtual {v0}, Lcom/ibopro/ultra/DemoReader;->cancel()V

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->demoReader:Lcom/ibopro/ultra/DemoReader;

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    :cond_18
    return-void
.end method

.method public chunk(Ljava/lang/String;)Ljava/lang/String;
    .registers 12
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    :try_start_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    if-eqz v0, :cond_47

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->input:Ljava/io/Reader;

    if-eqz v0, :cond_d

    invoke-virtual {v0}, Ljava/io/Reader;->close()V

    :cond_d
    iget-object v1, p0, Lcom/ibopro/ultra/MainActivity;->source:Ljava/lang/String;

    new-instance v2, Ljava/net/URL;

    invoke-direct {v2, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    new-instance v3, Ljava/net/URL;

    invoke-direct {v3, p1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_79

    invoke-virtual {v2}, Ljava/net/URL;->getAuthority()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3}, Ljava/net/URL;->getAuthority()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_79

    invoke-direct {p0, v3}, Lcom/ibopro/ultra/MainActivity;->openCatalog(Ljava/net/URL;)Ljava/io/InputStream;

    move-result-object v2

    const-string v3, "UTF-8"

    new-instance v4, Ljava/io/InputStreamReader;

    invoke-direct {v4, v2, v3}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    new-instance v0, Ljava/io/BufferedReader;

    invoke-direct {v0, v4}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->input:Ljava/io/Reader;

    :cond_47
    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->input:Ljava/io/Reader;

    if-eqz v0, :cond_75

    const v1, 0x10000

    new-array v2, v1, [C

    const v3, 0x0

    :cond_53
    const v4, 0x10000

    sub-int v4, v4, v3

    invoke-virtual {v0, v2, v3, v4}, Ljava/io/Reader;->read([CII)I

    move-result v5

    if-lez v5, :cond_62

    add-int v3, v3, v5

    if-lt v3, v1, :cond_53

    :cond_62
    if-eqz v3, :cond_6d

    const v1, 0x0

    new-instance v4, Ljava/lang/String;

    invoke-direct {v4, v2, v1, v3}, Ljava/lang/String;-><init>([CII)V

    return-object v4

    :cond_6d
    invoke-virtual {v0}, Ljava/io/Reader;->close()V

    const v1, 0x0

    iput-object v1, p0, Lcom/ibopro/ultra/MainActivity;->input:Ljava/io/Reader;

    :cond_75
    const-string v1, ""

    return-object v1
    :try_end_78
    .catchall {:try_start_0 .. :try_end_78} :catchall_78

    :catchall_78
    move-exception v0

    :cond_79
    const v1, 0x0

    iput-object v1, p0, Lcom/ibopro/ultra/MainActivity;->input:Ljava/io/Reader;

    return-object v1
.end method

.method public command(Ljava/lang/String;I)V
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    new-instance v0, Lcom/ibopro/ultra/PlaybackCommand;

    invoke-direct {v0, p0, p1, p2}, Lcom/ibopro/ultra/PlaybackCommand;-><init>(Lcom/ibopro/ultra/MainActivity;Ljava/lang/String;I)V

    invoke-virtual {p0, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    return-void
.end method

.method public destination()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->destination:Ljava/lang/String;

    return-object v0
.end method

.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .registers 6

    iget v0, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    const/4 v1, 0x1

    if-eq v0, v1, :cond_8

    const/4 v1, 0x2

    if-ne v0, v1, :cond_2c

    :cond_8
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v1

    const/16 v2, 0x17

    if-eq v1, v2, :cond_18

    const/16 v2, 0x42

    if-eq v1, v2, :cond_18

    const/16 v2, 0xa0

    if-ne v1, v2, :cond_2c

    :cond_18
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v1

    const/4 v2, 0x1

    if-ne v1, v2, :cond_2a

    invoke-virtual {p1}, Landroid/view/KeyEvent;->isCanceled()Z

    move-result v1

    if-nez v1, :cond_2a

    const-string v1, "window.remotePlaybackOK && window.remotePlaybackOK()"

    invoke-direct {p0, v1}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    :cond_2a
    const/4 v0, 0x1

    return v0

    :cond_2c
    invoke-super {p0, p1}, Landroid/app/Activity;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result v0

    return v0
.end method

.method public movieFrame()V
    .registers 2

    const-string v0, "window.nativeMovieStarted && window.nativeMovieStarted()"

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    return-void
.end method

.method public onBackPressed()V
    .registers 11

    iget v0, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    const/4 v1, 0x2

    if-ne v0, v1, :cond_11

    const-string v0, ""

    const/4 v1, 0x7

    invoke-virtual {p0, v0, v1}, Lcom/ibopro/ultra/MainActivity;->applyPlaybackCommand(Ljava/lang/String;I)V

    const-string v0, "window.nativePlaybackView && window.nativePlaybackView(false)"

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    return-void

    :cond_11
    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const-string v1, "window.backTV ? window.backTV() : Imperium.command(\"\",4)"

    const v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .registers 12

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const-string v1, "window.videoTap()"

    const v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method

.method public onCreate(Landroid/os/Bundle;)V
    .registers 12

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    :try_start_3
    const v2, 0x1

    invoke-virtual {p0, v2}, Landroid/app/Activity;->requestWindowFeature(I)Z

    invoke-virtual {p0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v2

    const v3, 0x480

    invoke-virtual {v2, v3}, Landroid/view/Window;->addFlags(I)V

    invoke-virtual {p0}, Landroid/app/Activity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    const-string v1, "source"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    iput-object v2, p0, Lcom/ibopro/ultra/MainActivity;->source:Ljava/lang/String;

    const-string v1, "destination"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    iput-object v2, p0, Lcom/ibopro/ultra/MainActivity;->destination:Ljava/lang/String;

    const-string v1, "section"

    const v3, 0x1

    invoke-virtual {v0, v1, v3}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I

    move-result v2

    iput v2, p0, Lcom/ibopro/ultra/MainActivity;->section:I

    new-instance v0, Landroid/widget/FrameLayout;

    invoke-direct {v0, p0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->frame:Landroid/widget/FrameLayout;

    new-instance v1, Landroid/webkit/WebView;

    invoke-direct {v1, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object v1, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const v2, -0xf4f3f1

    invoke-virtual {v1, v2}, Landroid/view/View;->setBackgroundColor(I)V

    invoke-virtual {v1}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v2

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setMediaPlaybackRequiresUserGesture(Z)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowFileAccessFromFileURLs(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setAllowUniversalAccessFromFileURLs(Z)V

    const v3, 0x0

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setMixedContentMode(I)V

    const-string v2, "Imperium"

    invoke-virtual {v1, p0, v2}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/VideoView;

    invoke-direct {v2, p0}, Landroid/widget/VideoView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Lcom/ibopro/ultra/MainActivity;->video:Landroid/widget/VideoView;

    const v3, 0x8

    invoke-virtual {v2, v3}, Landroid/view/View;->setVisibility(I)V

    invoke-virtual {v2, p0}, Landroid/widget/VideoView;->setOnErrorListener(Landroid/media/MediaPlayer$OnErrorListener;)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v0, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v3, Lcom/ibopro/ultra/PlayerOptions;

    invoke-direct {v3, p0, v0}, Lcom/ibopro/ultra/PlayerOptions;-><init>(Landroid/app/Activity;Landroid/widget/FrameLayout;)V

    iput-object v3, p0, Lcom/ibopro/ultra/MainActivity;->options:Lcom/ibopro/ultra/PlayerOptions;

    invoke-virtual {v2, v3}, Landroid/widget/VideoView;->setOnPreparedListener(Landroid/media/MediaPlayer$OnPreparedListener;)V

    invoke-virtual {v2, v3}, Landroid/widget/VideoView;->setOnInfoListener(Landroid/media/MediaPlayer$OnInfoListener;)V

    new-instance v4, Lcom/ibopro/ultra/RemoteBar;

    invoke-direct {v4, p0}, Lcom/ibopro/ultra/RemoteBar;-><init>(Landroid/content/Context;)V

    invoke-virtual {v3, v4, v2}, Lcom/ibopro/ultra/PlayerOptions;->bindController(Landroid/widget/MediaController;Landroid/widget/VideoView;)V

    iput-object v4, p0, Lcom/ibopro/ultra/MainActivity;->controller:Landroid/widget/MediaController;

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setContentView(Landroid/view/View;)V

    invoke-virtual {v1}, Landroid/view/View;->requestFocus()Z

    const-string v3, "file:///android_asset/tv.html"

    invoke-virtual {v1, v3}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V
    :try_end_ba
    .catchall {:try_start_3 .. :try_end_ba} :catchall_bb

    return-void

    :catchall_bb
    move-exception v0

    const v1, 0x1

    invoke-virtual {p0, v1}, Landroid/app/Activity;->setResult(I)V

    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    return-void
.end method

.method public onDestroy()V
    .registers 11

    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->releaseRecovery()V

    invoke-virtual {p0}, Lcom/ibopro/ultra/MainActivity;->cancelRead()V

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->video:Landroid/widget/VideoView;

    if-eqz v0, :cond_d

    invoke-virtual {v0}, Landroid/widget/VideoView;->stopPlayback()V

    :cond_d
    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    if-eqz v0, :cond_1e

    const-string v1, "Imperium"

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->removeJavascriptInterface(Ljava/lang/String;)V

    iget-object v1, p0, Lcom/ibopro/ultra/MainActivity;->frame:Landroid/widget/FrameLayout;

    invoke-virtual {v1}, Landroid/view/ViewGroup;->removeAllViews()V

    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V

    :cond_1e
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method public onError(Landroid/media/MediaPlayer;II)Z
    .registers 14

    iget-object v3, p0, Lcom/ibopro/ultra/MainActivity;->video:Landroid/widget/VideoView;

    const v4, 0x8

    invoke-virtual {v3, v4}, Landroid/view/View;->setVisibility(I)V

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const-string v1, "window.playError()"

    const v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    const v0, 0x1

    return v0
.end method

.method public onPause()V
    .registers 11

    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->video:Landroid/widget/VideoView;

    if-eqz v0, :cond_a

    invoke-virtual {v0}, Landroid/widget/VideoView;->pause()V

    :cond_a
    return-void
.end method

.method public onRestart()V
    .registers 2

    invoke-super {p0}, Landroid/app/Activity;->onRestart()V

    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->isDemoScreen()Z

    move-result v0

    if-eqz v0, :cond_e

    const-string v0, "window.demoVisible && window.demoVisible()"

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    :cond_e
    return-void
.end method

.method public onStop()V
    .registers 4

    invoke-super {p0}, Landroid/app/Activity;->onStop()V

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->recovery:Lcom/ibopro/ultra/Recovery;

    if-eqz v0, :cond_f

    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->releaseRecovery()V

    const-string v0, "window.recoveryEvent(4)"

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    :cond_f
    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->isDemoScreen()Z

    move-result v0

    if-eqz v0, :cond_29

    invoke-virtual {p0}, Lcom/ibopro/ultra/MainActivity;->cancelRead()V

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->video:Landroid/widget/VideoView;

    if-eqz v0, :cond_24

    invoke-virtual {v0}, Landroid/widget/VideoView;->stopPlayback()V

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroid/view/View;->setVisibility(I)V

    :cond_24
    const-string v0, "window.demoHidden && window.demoHidden()"

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/MainActivity;->notifyPlaybackView(Ljava/lang/String;)V

    :cond_29
    return-void
.end method

.method public pollRead()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v1, p0, Lcom/ibopro/ultra/MainActivity;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    if-eqz v1, :cond_b

    invoke-virtual {v1}, Ljava/util/concurrent/ArrayBlockingQueue;->poll()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    return-object v0

    :cond_b
    const-string v0, "!"

    return-object v0
.end method

.method public resolvedCatalog()Ljava/lang/String;
    .registers 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->demoReader:Lcom/ibopro/ultra/DemoReader;

    if-eqz v0, :cond_7

    iget-object v0, v0, Lcom/ibopro/ultra/DemoReader;->address:Ljava/lang/String;

    return-object v0

    :cond_7
    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->catalogAddress:Ljava/lang/String;

    return-object v0
.end method

.method public run()V
    .registers 11

    :try_start_0
    iget v0, p0, Lcom/ibopro/ultra/MainActivity;->commandId:I

    iget-object v1, p0, Lcom/ibopro/ultra/MainActivity;->video:Landroid/widget/VideoView;

    iget-object v2, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const v3, 0x5

    if-ne v0, v3, :cond_15

    const v4, 0x1

    invoke-virtual {p0, v4}, Landroid/app/Activity;->setResult(I)V

    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    return-void

    :cond_15
    const v3, 0x4

    if-ne v0, v3, :cond_1e

    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    return-void

    :cond_1e
    const v3, 0x3

    if-ne v0, v3, :cond_36

    const/4 v3, 0x0

    iput v3, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    invoke-virtual {v1}, Landroid/widget/VideoView;->stopPlayback()V

    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->resetOptions()V

    const v3, 0x8

    invoke-virtual {v1, v3}, Landroid/view/View;->setVisibility(I)V

    invoke-virtual {v2}, Landroid/view/View;->requestFocus()Z

    return-void

    :cond_36
    const v3, 0x8

    if-ne v0, v3, :cond_49

    invoke-virtual {v1}, Landroid/widget/VideoView;->isPlaying()Z

    move-result v4

    if-eqz v4, :cond_45

    invoke-virtual {v1}, Landroid/widget/VideoView;->pause()V

    return-void

    :cond_45
    invoke-virtual {v1}, Landroid/widget/VideoView;->start()V

    return-void

    :cond_49
    const v3, 0x9

    if-ne v0, v3, :cond_55

    const v3, 0x1

    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->clearCache(Z)V

    return-void

    :cond_55
    const v3, 0x14

    if-lt v0, v3, :cond_9f

    const-string v4, "android.intent.action.VIEW"

    new-instance v5, Landroid/content/Intent;

    invoke-direct {v5, v4}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const v3, 0x18

    if-ne v0, v3, :cond_73

    invoke-static/range {p0 .. p0}, Lcom/ibopro/ultra/Server;->root(Landroid/content/Context;)Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v7

    invoke-virtual {v5, v7}, Landroid/content/Intent;->setData(Landroid/net/Uri;)Landroid/content/Intent;

    goto/16 :goto_9b

    :cond_73
    iget-object v6, p0, Lcom/ibopro/ultra/MainActivity;->media:Ljava/lang/String;

    invoke-static {v6}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v7

    const/16 v3, 0x19

    if-ne v0, v3, :cond_82

    invoke-virtual {v5, v7}, Landroid/content/Intent;->setData(Landroid/net/Uri;)Landroid/content/Intent;

    goto/16 :goto_9b

    :cond_82
    const-string v6, "video/*"

    invoke-virtual {v5, v7, v6}, Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;

    const v3, 0x15

    if-ne v0, v3, :cond_91

    const-string v6, "org.videolan.vlc"

    invoke-virtual {v5, v6}, Landroid/content/Intent;->setPackage(Ljava/lang/String;)Landroid/content/Intent;

    :cond_91
    const v3, 0x16

    if-ne v0, v3, :cond_9b

    const-string v6, "com.mxtech.videoplayer.ad"

    invoke-virtual {v5, v6}, Landroid/content/Intent;->setPackage(Ljava/lang/String;)Landroid/content/Intent;

    :cond_9b
    :goto_9b
    invoke-virtual {p0, v5}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V

    return-void

    :cond_9f
    const v3, 0xa

    if-lt v0, v3, :cond_ab

    invoke-virtual {p0, v0}, Landroid/app/Activity;->setResult(I)V

    invoke-virtual {p0}, Landroid/app/Activity;->finish()V

    return-void

    :cond_ab
    const v3, -0x1

    const v5, 0x11

    new-instance v4, Landroid/widget/FrameLayout$LayoutParams;

    invoke-direct {v4, v3, v3, v5}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    invoke-virtual {p0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v7

    invoke-virtual {v7}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v7

    const v6, 0x1706

    invoke-virtual {v7, v6}, Landroid/view/View;->setSystemUiVisibility(I)V

    const v3, 0x1

    if-eq v0, v3, :cond_f0

    const v3, 0x7

    if-eq v0, v3, :cond_f0

    const/4 v3, 0x6

    if-eq v0, v3, :cond_e1

    const/4 v5, 0x0

    iput v5, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    iget-object v5, p0, Lcom/ibopro/ultra/MainActivity;->controller:Landroid/widget/MediaController;

    invoke-virtual {v1, v5}, Landroid/widget/VideoView;->setMediaController(Landroid/widget/MediaController;)V

    const v5, 0x1

    invoke-virtual {v1, v5}, Landroid/view/View;->setFocusable(Z)V

    goto/16 :goto_138

    :cond_e1
    const/4 v5, 0x2

    iput v5, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    const/4 v5, 0x0

    invoke-virtual {v1, v5}, Landroid/widget/VideoView;->setMediaController(Landroid/widget/MediaController;)V

    invoke-virtual {v1, v5}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2}, Landroid/view/View;->requestFocus()Z

    goto/16 :goto_138

    :cond_f0
    const/4 v5, 0x1

    iput v5, p0, Lcom/ibopro/ultra/MainActivity;->playbackMode:I

    invoke-virtual {v2}, Landroid/view/View;->getWidth()I

    move-result v5

    mul-int/lit8 v5, v5, 0x35

    div-int/lit8 v5, v5, 0x64

    invoke-virtual {v2}, Landroid/view/View;->getHeight()I

    move-result v6

    mul-int/lit8 v6, v6, 0xa

    div-int/lit8 v6, v6, 0x64

    invoke-virtual {v2}, Landroid/view/View;->getWidth()I

    move-result v7

    mul-int/lit8 v7, v7, 0x2

    div-int/lit8 v7, v7, 0x64

    invoke-virtual {v2}, Landroid/view/View;->getHeight()I

    move-result v8

    mul-int/lit8 v8, v8, 0x2c

    div-int/lit8 v8, v8, 0x64

    const/16 v9, 0x33

    iput v9, v4, Landroid/widget/FrameLayout$LayoutParams;->gravity:I

    invoke-virtual {v2}, Landroid/view/View;->getWidth()I

    move-result v9

    sub-int/2addr v9, v5

    sub-int/2addr v9, v7

    iput v9, v4, Landroid/view/ViewGroup$LayoutParams;->width:I

    invoke-virtual {v2}, Landroid/view/View;->getHeight()I

    move-result v9

    sub-int/2addr v9, v6

    sub-int/2addr v9, v8

    iput v9, v4, Landroid/view/ViewGroup$LayoutParams;->height:I

    const/4 v7, 0x0

    const/4 v8, 0x0

    invoke-virtual {v4, v5, v6, v7, v8}, Landroid/widget/FrameLayout$LayoutParams;->setMargins(IIII)V

    const v5, 0x0

    invoke-virtual {v1, v5}, Landroid/widget/VideoView;->setMediaController(Landroid/widget/MediaController;)V

    invoke-virtual {v1, v5}, Landroid/view/View;->setFocusable(Z)V

    invoke-virtual {v2}, Landroid/view/View;->requestFocus()Z

    :goto_138
    invoke-direct {p0}, Lcom/ibopro/ultra/MainActivity;->resetOptions()V

    invoke-virtual {v1, v4}, Landroid/view/View;->setLayoutParams(Landroid/view/ViewGroup$LayoutParams;)V

    const v3, 0x0

    invoke-virtual {v1, v3}, Landroid/view/View;->setVisibility(I)V

    const v3, 0x6

    if-ge v0, v3, :cond_151

    iget-object v3, p0, Lcom/ibopro/ultra/MainActivity;->media:Ljava/lang/String;

    invoke-virtual {v1, v3}, Landroid/widget/VideoView;->setVideoPath(Ljava/lang/String;)V

    invoke-virtual {v1}, Landroid/widget/VideoView;->start()V

    :cond_151
    const v3, 0x2

    if-eq v0, v3, :cond_157

    goto :goto_15a

    :cond_157
    invoke-virtual {v1}, Landroid/view/View;->requestFocus()Z
    :try_end_15a
    .catchall {:try_start_0 .. :try_end_15a} :catchall_15b

    :goto_15a
    return-void

    :catchall_15b
    move-exception v0

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->web:Landroid/webkit/WebView;

    const-string v1, "window.nativeFailure()"

    const v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method

.method public section()I
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget v0, p0, Lcom/ibopro/ultra/MainActivity;->section:I

    return v0
.end method

.method public source()Ljava/lang/String;
    .registers 11
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/ibopro/ultra/MainActivity;->source:Ljava/lang/String;

    return-object v0
.end method

.method public startDemoRead(Ljava/lang/String;)V
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    invoke-virtual {p0}, Lcom/ibopro/ultra/MainActivity;->cancelRead()V

    iget-object v1, p0, Lcom/ibopro/ultra/MainActivity;->source:Ljava/lang/String;

    new-instance v0, Lcom/ibopro/ultra/DemoReader;

    invoke-direct {v0, v1, p1}, Lcom/ibopro/ultra/DemoReader;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    iget-object v1, v0, Lcom/ibopro/ultra/DemoReader;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    iput-object v1, p0, Lcom/ibopro/ultra/MainActivity;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->demoReader:Lcom/ibopro/ultra/DemoReader;

    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    return-void
.end method

.method public startRead(Ljava/lang/String;)V
    .registers 12
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    invoke-virtual {p0}, Lcom/ibopro/ultra/MainActivity;->cancelRead()V

    const v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/MainActivity;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    :try_start_8
    iget-object v2, p0, Lcom/ibopro/ultra/MainActivity;->source:Ljava/lang/String;

    const v4, 0x4

    new-instance v3, Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-direct {v3, v4}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    new-instance v4, Lcom/ibopro/ultra/Highlights;

    invoke-direct {v4, v2, p1, v3}, Lcom/ibopro/ultra/Highlights;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/ArrayBlockingQueue;)V

    iput-object v3, p0, Lcom/ibopro/ultra/MainActivity;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    iput-object v4, p0, Lcom/ibopro/ultra/MainActivity;->fetcher:Lcom/ibopro/ultra/Highlights;

    invoke-virtual {v4}, Ljava/lang/Thread;->start()V
    :try_end_1e
    .catchall {:try_start_8 .. :try_end_1e} :catchall_1f

    return-void

    :catchall_1f
    move-exception v0

    return-void
.end method

.method public tvTheme()Ljava/lang/String;
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    const-string v0, "imperium_theme"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "tvTheme"

    const-string v2, "theme_1"

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
