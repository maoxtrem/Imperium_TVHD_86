.class final Lcom/ibopro/ultra/PlaybackCommand;
.super Ljava/lang/Object;

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field private final action:I

.field private final activity:Lcom/ibopro/ultra/MainActivity;

.field private final url:Ljava/lang/String;


# direct methods
.method public constructor <init>(Lcom/ibopro/ultra/MainActivity;Ljava/lang/String;I)V
    .registers 4

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/PlaybackCommand;->activity:Lcom/ibopro/ultra/MainActivity;

    iput-object p2, p0, Lcom/ibopro/ultra/PlaybackCommand;->url:Ljava/lang/String;

    iput p3, p0, Lcom/ibopro/ultra/PlaybackCommand;->action:I

    return-void
.end method


# virtual methods
.method public run()V
    .registers 4

    iget-object v0, p0, Lcom/ibopro/ultra/PlaybackCommand;->activity:Lcom/ibopro/ultra/MainActivity;

    iget-object v1, p0, Lcom/ibopro/ultra/PlaybackCommand;->url:Ljava/lang/String;

    iget v2, p0, Lcom/ibopro/ultra/PlaybackCommand;->action:I

    invoke-virtual {v0, v1, v2}, Lcom/ibopro/ultra/MainActivity;->applyPlaybackCommand(Ljava/lang/String;I)V

    return-void
.end method
