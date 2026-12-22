.class final Lcom/ibopro/ultra/PlayerOptions;
.super Ljava/lang/Object;

# interfaces
.implements Landroid/view/View$OnClickListener;
.implements Landroid/media/MediaPlayer$OnPreparedListener;
.implements Landroid/media/MediaPlayer$OnInfoListener;
.implements Landroid/media/MediaPlayer$OnTimedTextListener;
.implements Landroid/content/DialogInterface$OnClickListener;
.implements Ljava/lang/Runnable;


# instance fields
.field private final activity:Landroid/app/Activity;

.field private anchor:Landroid/widget/VideoView;

.field private final caption:Landroid/widget/TextView;

.field private controller:Landroid/widget/MediaController;

.field private indices:Ljava/util/ArrayList;

.field private player:Landroid/media/MediaPlayer;


# direct methods
.method constructor <init>(Landroid/app/Activity;Landroid/widget/FrameLayout;)V
    .registers 9

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/PlayerOptions;->activity:Landroid/app/Activity;

    const/4 v3, -0x2

    new-instance v0, Landroid/widget/TextView;

    invoke-direct {v0, p1}, Landroid/widget/TextView;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->caption:Landroid/widget/TextView;

    const/4 v1, -0x1

    invoke-virtual {v0, v1}, Landroid/widget/TextView;->setTextColor(I)V

    const/high16 v2, 0x41b00000    # 22.0f

    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setTextSize(F)V

    const v2, -0x2fefeff0

    invoke-virtual {v0, v2}, Landroid/view/View;->setBackgroundColor(I)V

    const/16 v2, 0x10

    const/16 v4, 0x8

    invoke-virtual {v0, v2, v4, v2, v4}, Landroid/view/View;->setPadding(IIII)V

    new-instance v2, Landroid/widget/FrameLayout$LayoutParams;

    const/16 v4, 0x51

    invoke-direct {v2, v3, v3, v4}, Landroid/widget/FrameLayout$LayoutParams;-><init>(III)V

    const/16 v4, 0x58

    const/4 v5, 0x0

    invoke-virtual {v2, v5, v5, v5, v4}, Landroid/view/ViewGroup$MarginLayoutParams;->setMargins(IIII)V

    invoke-virtual {p2, v0, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroid/view/View;->setVisibility(I)V

    return-void
.end method

.method private mount(Landroid/widget/MediaController;)V
    .registers 11

    invoke-virtual {p1}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object v0

    invoke-virtual {v0}, Landroid/content/Context;->getResources()Landroid/content/res/Resources;

    move-result-object v1

    const-string v2, "pause"

    const-string v3, "id"

    const-string v4, "android"

    invoke-virtual {v1, v2, v3, v4}, Landroid/content/res/Resources;->getIdentifier(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)I

    move-result v1

    if-eqz v1, :cond_a2

    invoke-virtual {p1, v1}, Landroid/view/View;->findViewById(I)Landroid/view/View;

    move-result-object v4

    if-eqz v4, :cond_a2

    invoke-virtual {v4}, Landroid/view/View;->getParent()Landroid/view/ViewParent;

    move-result-object v5

    instance-of v6, v5, Landroid/widget/LinearLayout;

    if-eqz v6, :cond_a2

    check-cast v5, Landroid/widget/LinearLayout;

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, v0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    const-string v3, "\u25a0 Parar"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/16 v3, 0x55

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setMinWidth(I)V

    const v3, 0x41500000    # 13.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v5, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, v0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    const-string v3, "\u266b Audio"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/16 v3, 0x56

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setMinWidth(I)V

    const v3, 0x41500000    # 13.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v5, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    new-instance v2, Landroid/widget/Button;

    invoke-direct {v2, v0}, Landroid/widget/Button;-><init>(Landroid/content/Context;)V

    const-string v3, "CC Subt\u00edtulos"

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/16 v3, 0x57

    invoke-virtual {v2, v3}, Landroid/view/View;->setId(I)V

    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setAllCaps(Z)V

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setMinWidth(I)V

    const v3, 0x41500000    # 13.0f

    invoke-virtual {v2, v3}, Landroid/widget/TextView;->setTextSize(F)V

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v2, p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V

    invoke-virtual {v5, v2}, Landroid/view/ViewGroup;->addView(Landroid/view/View;)V

    const-string v3, "imperium-playback-settings"

    invoke-virtual {v2, v3}, Landroid/view/View;->setTag(Ljava/lang/Object;)V

    const/4 v3, 0x1

    invoke-virtual {v4, v3}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v4}, Landroid/view/View;->requestFocus()Z

    :cond_a2
    return-void
.end method

.method private toast(Ljava/lang/String;)V
    .registers 4

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->activity:Landroid/app/Activity;

    const/4 v1, 0x0

    invoke-static {v0, p1, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V

    return-void
.end method


# virtual methods
.method bindController(Landroid/widget/MediaController;Landroid/widget/VideoView;)V
    .registers 3

    iput-object p1, p0, Lcom/ibopro/ultra/PlayerOptions;->controller:Landroid/widget/MediaController;

    iput-object p2, p0, Lcom/ibopro/ultra/PlayerOptions;->anchor:Landroid/widget/VideoView;

    return-void
.end method

.method public onClick(Landroid/content/DialogInterface;I)V
    .registers 9

    :try_start_0
    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    if-eqz v0, :cond_3a

    iget-object v1, p0, Lcom/ibopro/ultra/PlayerOptions;->indices:Ljava/util/ArrayList;

    invoke-virtual {v1, p2}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Integer;

    invoke-virtual {v1}, Ljava/lang/Integer;->intValue()I

    move-result v1

    if-gez v1, :cond_1f

    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getTrackInfo()[Landroid/media/MediaPlayer$TrackInfo;

    move-result-object v2

    aget-object v2, v2, v1

    invoke-virtual {v2}, Landroid/media/MediaPlayer$TrackInfo;->getTrackType()I

    move-result v2

    const/4 v3, 0x2

    if-eq v2, v3, :cond_37

    :cond_1f
    const/4 v2, 0x3

    :cond_20
    invoke-virtual {v0, v2}, Landroid/media/MediaPlayer;->getSelectedTrack(I)I

    move-result v3

    if-ltz v3, :cond_29

    invoke-virtual {v0, v3}, Landroid/media/MediaPlayer;->deselectTrack(I)V

    :cond_29
    add-int/lit8 v2, v2, 0x1

    const/4 v3, 0x4

    if-le v2, v3, :cond_20

    iget-object v2, p0, Lcom/ibopro/ultra/PlayerOptions;->caption:Landroid/widget/TextView;

    const/16 v3, 0x8

    invoke-virtual {v2, v3}, Landroid/view/View;->setVisibility(I)V

    if-ltz v1, :cond_3a

    :cond_37
    invoke-virtual {v0, v1}, Landroid/media/MediaPlayer;->selectTrack(I)V
    :try_end_3a
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_3a} :catch_3b

    :cond_3a
    return-void

    :catch_3b
    move-exception v0

    const-string v0, "No se pudo cambiar esta pista."

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/PlayerOptions;->toast(Ljava/lang/String;)V

    return-void
.end method

.method public onClick(Landroid/view/View;)V
    .registers 13

    invoke-virtual {p1}, Landroid/view/View;->getId()I

    move-result v10

    const/16 v9, 0x55

    if-ne v10, v9, :cond_13

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->controller:Landroid/widget/MediaController;

    invoke-virtual {v0}, Landroid/widget/MediaController;->hide()V

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->onBackPressed()V

    return-void

    :cond_13
    :try_start_13
    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    if-nez v0, :cond_1d

    const-string v1, "Las pistas estar\u00e1n disponibles al cargar el video."

    invoke-direct {p0, v1}, Lcom/ibopro/ultra/PlayerOptions;->toast(Ljava/lang/String;)V

    return-void

    :cond_1d
    invoke-virtual {v0}, Landroid/media/MediaPlayer;->getTrackInfo()[Landroid/media/MediaPlayer$TrackInfo;

    move-result-object v1

    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    new-instance v3, Ljava/util/ArrayList;

    invoke-direct {v3}, Ljava/util/ArrayList;-><init>()V

    iput-object v3, p0, Lcom/ibopro/ultra/PlayerOptions;->indices:Ljava/util/ArrayList;

    const/4 v4, 0x0

    :goto_2e
    array-length v5, v1

    if-ge v4, v5, :cond_84

    aget-object v5, v1, v4

    invoke-virtual {v5}, Landroid/media/MediaPlayer$TrackInfo;->getTrackType()I

    move-result v6

    const/4 v7, 0x2

    if-eq v6, v7, :cond_47

    const/4 v7, 0x3

    if-eq v6, v7, :cond_40

    const/4 v7, 0x4

    if-ne v6, v7, :cond_81

    :cond_40
    const/16 v7, 0x56

    if-eq v10, v7, :cond_81

    const-string v7, "Subt\u00edtulos \u00b7 "

    goto :goto_4d

    :cond_47
    const/16 v7, 0x57

    if-eq v10, v7, :cond_81

    const-string v7, "Audio \u00b7 "

    :goto_4d
    invoke-virtual {v5}, Landroid/media/MediaPlayer$TrackInfo;->getLanguage()Ljava/lang/String;

    move-result-object v8

    if-eqz v8, :cond_65

    const-string v9, "und"

    invoke-virtual {v9, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-nez v9, :cond_65

    new-instance v5, Ljava/util/Locale;

    invoke-direct {v5, v8}, Ljava/util/Locale;-><init>(Ljava/lang/String;)V

    invoke-virtual {v5}, Ljava/util/Locale;->getDisplayLanguage()Ljava/lang/String;

    move-result-object v8

    goto :goto_67

    :cond_65
    const-string v8, "Idioma sin identificar"

    :goto_67
    invoke-virtual {v7, v8}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v0, v6}, Landroid/media/MediaPlayer;->getSelectedTrack(I)I

    move-result v8

    if-ne v8, v4, :cond_77

    const-string v8, "\u2713 "

    invoke-virtual {v8, v7}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    :cond_77
    invoke-virtual {v2, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-virtual {v3, v7}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_81
    add-int/lit8 v4, v4, 0x1

    goto :goto_2e

    :cond_84
    invoke-virtual {v2}, Ljava/util/ArrayList;->isEmpty()Z

    move-result v4

    if-eqz v4, :cond_90

    const-string v4, "Este video no tiene pistas seleccionables."

    invoke-direct {p0, v4}, Lcom/ibopro/ultra/PlayerOptions;->toast(Ljava/lang/String;)V

    return-void

    :cond_90
    const/16 v4, 0x56

    if-eq v10, v4, :cond_a1

    const-string v4, "Desactivar subt\u00edtulos"

    invoke-virtual {v2, v4}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    const/4 v4, -0x1

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    :cond_a1
    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v4

    new-array v4, v4, [Ljava/lang/CharSequence;

    invoke-virtual {v2, v4}, Ljava/util/ArrayList;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object v4

    check-cast v4, [Ljava/lang/CharSequence;

    iget-object v5, p0, Lcom/ibopro/ultra/PlayerOptions;->activity:Landroid/app/Activity;

    new-instance v6, Landroid/app/AlertDialog$Builder;

    invoke-direct {v6, v5}, Landroid/app/AlertDialog$Builder;-><init>(Landroid/content/Context;)V

    const-string v7, "Audio y subt\u00edtulos"

    invoke-virtual {v6, v7}, Landroid/app/AlertDialog$Builder;->setTitle(Ljava/lang/CharSequence;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v6, v4, p0}, Landroid/app/AlertDialog$Builder;->setItems([Ljava/lang/CharSequence;Landroid/content/DialogInterface$OnClickListener;)Landroid/app/AlertDialog$Builder;

    invoke-virtual {v6}, Landroid/app/AlertDialog$Builder;->show()Landroid/app/AlertDialog;
    :try_end_bf
    .catch Ljava/lang/Exception; {:try_start_13 .. :try_end_bf} :catch_c0

    return-void

    :catch_c0
    move-exception v0

    const-string v0, "Este formato no expone pistas seleccionables."

    invoke-direct {p0, v0}, Lcom/ibopro/ultra/PlayerOptions;->toast(Ljava/lang/String;)V

    return-void
.end method

.method public onInfo(Landroid/media/MediaPlayer;II)Z
    .registers 5

    const/4 v0, 0x3

    if-ne p2, v0, :cond_e

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    if-ne p1, v0, :cond_e

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->activity:Landroid/app/Activity;

    check-cast v0, Lcom/ibopro/ultra/MainActivity;

    invoke-virtual {v0}, Lcom/ibopro/ultra/MainActivity;->movieFrame()V

    :cond_e
    const/4 v0, 0x0

    return v0
.end method

.method public onPrepared(Landroid/media/MediaPlayer;)V
    .registers 2

    iput-object p1, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    :try_start_2
    invoke-virtual {p1, p0}, Landroid/media/MediaPlayer;->setOnTimedTextListener(Landroid/media/MediaPlayer$OnTimedTextListener;)V

    iget-object p1, p0, Lcom/ibopro/ultra/PlayerOptions;->anchor:Landroid/widget/VideoView;

    if-eqz p1, :cond_c

    invoke-virtual {p1, p0}, Landroid/view/View;->post(Ljava/lang/Runnable;)Z
    :try_end_c
    .catch Ljava/lang/RuntimeException; {:try_start_2 .. :try_end_c} :catch_d

    :cond_c
    return-void

    :catch_d
    move-exception p1

    return-void
.end method

.method public onTimedText(Landroid/media/MediaPlayer;Landroid/media/TimedText;)V
    .registers 6

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    if-ne v0, p1, :cond_15

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->caption:Landroid/widget/TextView;

    const/16 v1, 0x8

    if-eqz p2, :cond_12

    invoke-virtual {p2}, Landroid/media/TimedText;->getText()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    const/4 v1, 0x0

    :cond_12
    invoke-virtual {v0, v1}, Landroid/view/View;->setVisibility(I)V

    :cond_15
    return-void
.end method

.method reset()V
    .registers 3

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->caption:Landroid/widget/TextView;

    const/16 v1, 0x8

    invoke-virtual {v0, v1}, Landroid/view/View;->setVisibility(I)V

    return-void
.end method

.method public run()V
    .registers 4

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->player:Landroid/media/MediaPlayer;

    if-eqz v0, :cond_13

    iget-object v0, p0, Lcom/ibopro/ultra/PlayerOptions;->controller:Landroid/widget/MediaController;

    if-eqz v0, :cond_13

    const-string v1, "imperium-playback-settings"

    invoke-virtual {v0, v1}, Landroid/view/View;->findViewWithTag(Ljava/lang/Object;)Landroid/view/View;

    move-result-object v1

    if-nez v1, :cond_13

    :try_start_10
    invoke-direct {p0, v0}, Lcom/ibopro/ultra/PlayerOptions;->mount(Landroid/widget/MediaController;)V
    :try_end_13
    .catch Ljava/lang/RuntimeException; {:try_start_10 .. :try_end_13} :catch_14

    :cond_13
    return-void

    :catch_14
    move-exception v0

    const-string v1, "ImperiumPlayer"

    const-string v2, "Native player settings could not be attached"

    invoke-static {v1, v2, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    return-void
.end method
