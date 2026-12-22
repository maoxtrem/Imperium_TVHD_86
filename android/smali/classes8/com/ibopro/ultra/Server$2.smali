.class Lcom/ibopro/ultra/Server$2;
.super Ljava/lang/Object;
.source "Server.java"

# interfaces
.implements Landroid/view/View$OnClickListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/ibopro/ultra/Server;->add(Landroid/app/Activity;Landroid/view/ViewGroup;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field private final synthetic val$a:Landroid/app/Activity;


# direct methods
.method constructor <init>(Landroid/app/Activity;)V
    .registers 2

    .line 44
    iput-object p1, p0, Lcom/ibopro/ultra/Server$2;->val$a:Landroid/app/Activity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onClick(Landroid/view/View;)V
    .registers 2

    .line 44
    iget-object p1, p0, Lcom/ibopro/ultra/Server$2;->val$a:Landroid/app/Activity;

    invoke-static {p1}, Lcom/ibopro/ultra/Server;->show(Landroid/app/Activity;)V

    return-void
.end method
