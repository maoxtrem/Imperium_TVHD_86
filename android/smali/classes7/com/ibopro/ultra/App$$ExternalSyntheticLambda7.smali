.class public final synthetic Lcom/ibopro/ultra/App$$ExternalSyntheticLambda7;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/media/MediaPlayer$OnCompletionListener;


# instance fields
.field public final synthetic f$0:Landroid/app/Dialog;


# direct methods
.method public synthetic constructor <init>(Landroid/app/Dialog;)V
    .registers 2

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda7;->f$0:Landroid/app/Dialog;

    return-void
.end method


# virtual methods
.method public final onCompletion(Landroid/media/MediaPlayer;)V
    .registers 3

    .line 0
    iget-object v0, p0, Lcom/ibopro/ultra/App$$ExternalSyntheticLambda7;->f$0:Landroid/app/Dialog;

    invoke-static {v0, p1}, Lcom/ibopro/ultra/App;->lambda$11(Landroid/app/Dialog;Landroid/media/MediaPlayer;)V

    return-void
.end method
