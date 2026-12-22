.class public Lcom/ibopro/ultra/RemoteBar;
.super Landroid/widget/MediaController;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .registers 2

    invoke-direct {p0, p1}, Landroid/widget/MediaController;-><init>(Landroid/content/Context;)V

    return-void
.end method


# virtual methods
.method public dispatchKeyEvent(Landroid/view/KeyEvent;)Z
    .registers 10

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v0

    const/16 v1, 0x15

    if-eq v0, v1, :cond_30

    const/16 v1, 0x16

    if-eq v0, v1, :cond_32

    const/16 v1, 0x17

    if-eq v0, v1, :cond_14

    const/16 v1, 0x42

    if-ne v0, v1, :cond_7f

    :cond_14
    invoke-virtual {p0}, Landroid/view/View;->findFocus()Landroid/view/View;

    move-result-object v2

    if-eqz v2, :cond_7f

    invoke-virtual {v2}, Landroid/view/View;->isClickable()Z

    move-result v1

    if-eqz v1, :cond_7f

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v1

    if-eqz v1, :cond_7d

    invoke-virtual {p1}, Landroid/view/KeyEvent;->isCanceled()Z

    move-result v1

    if-nez v1, :cond_7d

    invoke-virtual {v2}, Landroid/view/View;->performClick()Z

    goto :goto_7d

    :cond_30
    const/4 v3, -0x1

    goto :goto_33

    :cond_32
    const/4 v3, 0x1

    :goto_33
    const-string v1, "imperium-playback-settings"

    invoke-virtual {p0, v1}, Landroid/view/View;->findViewWithTag(Ljava/lang/Object;)Landroid/view/View;

    move-result-object v2

    if-eqz v2, :cond_7f

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v1

    if-nez v1, :cond_7d

    invoke-virtual {v2}, Landroid/view/View;->getParent()Landroid/view/ViewParent;

    move-result-object v4

    check-cast v4, Landroid/view/ViewGroup;

    invoke-virtual {p0}, Landroid/view/View;->findFocus()Landroid/view/View;

    move-result-object v5

    invoke-virtual {v4, v5}, Landroid/view/ViewGroup;->indexOfChild(Landroid/view/View;)I

    move-result v5

    invoke-virtual {v4}, Landroid/view/ViewGroup;->getChildCount()I

    move-result v6

    move v7, v6

    :cond_54
    if-lez v7, :cond_7d

    add-int/lit8 v7, v7, -0x1

    add-int/2addr v5, v3

    add-int/2addr v5, v6

    rem-int/2addr v5, v6

    invoke-virtual {v4, v5}, Landroid/view/ViewGroup;->getChildAt(I)Landroid/view/View;

    move-result-object v2

    invoke-virtual {v2}, Landroid/view/View;->isShown()Z

    move-result v1

    if-eqz v1, :cond_54

    invoke-virtual {v2}, Landroid/view/View;->isEnabled()Z

    move-result v1

    if-eqz v1, :cond_54

    invoke-virtual {v2}, Landroid/view/View;->isClickable()Z

    move-result v1

    if-eqz v1, :cond_54

    const/4 v1, 0x1

    invoke-virtual {v2, v1}, Landroid/view/View;->setFocusableInTouchMode(Z)V

    invoke-virtual {v2}, Landroid/view/View;->requestFocus()Z

    const/16 v1, 0x1770

    invoke-virtual {p0, v1}, Landroid/widget/MediaController;->show(I)V

    :cond_7d
    :goto_7d
    const/4 v0, 0x1

    return v0

    :cond_7f
    invoke-super {p0, p1}, Landroid/widget/MediaController;->dispatchKeyEvent(Landroid/view/KeyEvent;)Z

    move-result v0

    return v0
.end method
