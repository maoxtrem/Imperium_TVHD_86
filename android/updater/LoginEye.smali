.class public final Lcom/ibopro/ultra/LoginEye;
.super Landroid/widget/ImageButton;
.implements Landroid/view/View$OnClickListener;
.field private input:Landroid/widget/EditText;

.method public constructor <init>(Landroid/content/Context;Landroid/widget/EditText;)V
 .locals 5
 invoke-direct {p0,p1}, Landroid/widget/ImageButton;-><init>(Landroid/content/Context;)V
 iput-object p2,p0,Lcom/ibopro/ultra/LoginEye;->input:Landroid/widget/EditText;
 invoke-virtual {p0,p0}, Landroid/view/View;->setOnClickListener(Landroid/view/View$OnClickListener;)V
 new-instance v0,Landroid/graphics/drawable/StateListDrawable;
 invoke-direct {v0},Landroid/graphics/drawable/StateListDrawable;-><init>()V
 const v1,0x101009c
 filled-new-array {v1},[I
 move-result-object v1
 new-instance v2,Landroid/graphics/drawable/GradientDrawable;
 invoke-direct {v2},Landroid/graphics/drawable/GradientDrawable;-><init>()V
 const v3,0xff77511e
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setColor(I)V
 const v3,0x41700000
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V
 const/4 v3,5
 const v4,0xffffcf69
 invoke-virtual {v2,v3,v4},Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V
 invoke-virtual {v0,v1,v2},Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V
 const/4 v1,0
 new-array v1,v1,[I
 new-instance v2,Landroid/graphics/drawable/GradientDrawable;
 invoke-direct {v2},Landroid/graphics/drawable/GradientDrawable;-><init>()V
 const v3,0xff25232a
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setColor(I)V
 const v3,0x41700000
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V
 const/4 v3,2
 const v4,0xff9c804b
 invoke-virtual {v2,v3,v4},Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V
 invoke-virtual {v0,v1,v2},Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V
 invoke-virtual {p0,v0},Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V
 const/4 v0,1
 invoke-virtual {p0,v0}, Landroid/view/View;->setFocusable(Z)V
 sget-object v0,Landroid/widget/ImageView$ScaleType;->FIT_CENTER:Landroid/widget/ImageView$ScaleType;
 invoke-virtual {p0,v0}, Landroid/widget/ImageView;->setScaleType(Landroid/widget/ImageView$ScaleType;)V
 invoke-static {},Landroid/view/View;->generateViewId()I
 move-result v0
 invoke-virtual {p0,v0},Landroid/view/View;->setId(I)V
 invoke-virtual {p2,v0},Landroid/view/View;->setNextFocusRightId(I)V
 invoke-static {},Landroid/view/View;->generateViewId()I
 move-result v0
 invoke-virtual {p2,v0},Landroid/view/View;->setId(I)V
 invoke-virtual {p0,v0},Landroid/view/View;->setNextFocusLeftId(I)V
 const/4 v0,0
 invoke-direct {p0,v0},Lcom/ibopro/ultra/LoginEye;->reveal(Z)V
 return-void
.end method

.method private reveal(Z)V
 .locals 5
 iget-object v0,p0,Lcom/ibopro/ultra/LoginEye;->input:Landroid/widget/EditText;
 invoke-virtual {v0},Landroid/widget/TextView;->getSelectionEnd()I
 move-result v1
 if-eqz p1,:mask
 const/4 v2,0
 const-string v3,"Ocultar contraseña"
 const-string v4,"iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAAC8ElEQVR4nO2cW3LDIAxFlW4kW8vSurWuJP3y1PHUid66eO75TW0EBzCWoSKEEEIIIYQQQggha/D8+X5Ox7A6X94Lt8anhBguAcdGpwQ/ZgFnjU0JPswCbvfH7ew3SrDjmoIoIQ/3Q5gScnALEKGEDEICRCghSliACCVESBEgQgleThvNy7vGficpct+K8rooCTBDQsWoQRRSFpBHQudUhSKjNAiNBITnw6SM8oIRGljLhIiWAleSINIroq2gDAmWhomW1yUBdgRUNABKHC/3r7y5iL3SHT0PKaaRZeg7uh+EljgrYmt/EdMwsRrRxpwdW1ouaCOjIhOrpqk39FSbmuCOFa3KHUXw1MNLWgUjQVsldEjrktASrCbQT406tYTMqNvb6yMXi+QGiJoBrZQQeghnB4by8nXkU1yRMtJXQRvexlxVgpfw3tD/CM+LC0pwv3h6LqpehXhXIF0rl8z6l01BXrQ96b+/u90ft8r5uoK0zbkiOHmc8gxm4lRkEoDU+BurS4CagryCrb0OaRpSC5js/dv9rRJWGAUqAUhTz6pZ1DOgpiAtaBLO0MSypACRNSRoRodKAGplEeKKlqMeAZOV7VodWcl4NkJNQV0JPJR9oSJGAai9TQTnLdway1LHVFEkXDoZp0mmRQ6LI00/IoFPkggpaS9VJ3U894U9J1zZU73xVXS6sinoahKqRmTZQW0RDAkZIxV2V4Sm8EkJ3iyq5ffxfUEbnSuQijdjy5ZJTVlaxveGdpN1cBBub+jG1DZvC0jb59NXQZMHsbVEGjC740As89A+6J+xzAmZPQiVPIIU03jy6gyU7YnLn5Lc0/nwy3zGLD8C9qB8r7UCtzvai2b/5hQT3zrGGwJhREweHBwXsAfp/wV1SYASsAfhvFiHBFgBRxBPScIl465KpQS4j/KIVK6OKEBJlQQKMFAhgQKMZEugAAdjh/TIH5c8pLcaZxJKN+eSV46NjZpovDwISUVCCCGEEEIIIYSQD/wCt0NVkygJaxYAAAAASUVORK5CYII="
 goto :apply
 :mask
 invoke-static {},Landroid/text/method/PasswordTransformationMethod;->getInstance()Landroid/text/method/PasswordTransformationMethod;
 move-result-object v2
 const-string v3,"Mostrar contraseña"
 const-string v4,"iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAACQElEQVR4nO2cW3KDMAxFlW6kW+vSurWuJP3KDGEg8UOPa3LOb4ok34uNCgYzAAAAAAAAAAAAAAAAAAAAgCtyqy6glfvf7733mNv3j/z4ZAscEfwdioZIFRQh+hkqZpQXkSn6GZVmlCVWEH5PhRHpCRWF35NpRKoBs+L3CJOZaypPRhKVFlKljqf4kcHN+gedceYp1RQWuGeQlV1IdZ0hA28dlEovblZX85dnMLM1xTdrr8e7i3MVoaU4NeGPyByHmxiZRb/KlZHDM1dKsR6FVrWQ0WObvgaoij9z3JZ39c/mmDJAWXyv481iTXDvgh4oiO8ZJ6p5GDYg+kLo3e5FmzAaf0goBfGP8mR1Lp7jD1uCRmm5rpwN8tVvrfGz6TYgowefjV9ZR6/BXQasIP7o3/fiZYLUEpS1PCgtQ80GrHT2zx7nEb/V5CYDKsVXp/xWBJzTMgswIJCW2dFkQMR/gFch7WZcpQmVd0NH47deG6SWoLS9OEKNQ5cBK82CFc5+s4EZsIIJq4hvJrYEmbU9/DgT4NVvrfGzGS5G4ZZ0L2q3os0mZkD0UuR9piqKbxa4BCmZoDojzSYNyHj4MSue+taU6RmgbIK6+GbsjBvK4ZmLvaEHLLk39MGqu6PNamp374KqtnnPUnXi8IbMFd+Q2aL0PtYDpZp4S7Kgjqf4kcH38J7wQZ6MJFvULr5HXPZN+S2KRnzEtyL2KBjxkV9LOYLvBQmh+kDGG7mCzlBsIQEAAAAAAAAAAAAAAAAAAECYf0u1sF1LEkmQAAAAAElFTkSuQmCC"
 :apply
 invoke-virtual {v0,v2},Landroid/widget/TextView;->setTransformationMethod(Landroid/text/method/TransformationMethod;)V
 if-ltz v1,:label
 invoke-virtual {v0,v1},Landroid/widget/EditText;->setSelection(I)V
 :label
 invoke-virtual {p0,v3},Landroid/view/View;->setContentDescription(Ljava/lang/CharSequence;)V
 const/4 v2,0
 invoke-static {v4,v2},Landroid/util/Base64;->decode(Ljava/lang/String;I)[B
 move-result-object v4
 array-length v3,v4
 invoke-static {v4,v2,v3},Landroid/graphics/BitmapFactory;->decodeByteArray([BII)Landroid/graphics/Bitmap;
 move-result-object v4
 invoke-virtual {p0,v4},Landroid/widget/ImageView;->setImageBitmap(Landroid/graphics/Bitmap;)V
 return-void
.end method

.method public onClick(Landroid/view/View;)V
 .locals 1
 iget-object v0,p0,Lcom/ibopro/ultra/LoginEye;->input:Landroid/widget/EditText;
 invoke-virtual {v0},Landroid/widget/TextView;->getTransformationMethod()Landroid/text/method/TransformationMethod;
 move-result-object v0
 instance-of v0,v0,Landroid/text/method/PasswordTransformationMethod;
 invoke-direct {p0,v0},Lcom/ibopro/ultra/LoginEye;->reveal(Z)V
 return-void
.end method

.method public onWindowVisibilityChanged(I)V
 .locals 1
 invoke-super {p0,p1},Landroid/widget/ImageButton;->onWindowVisibilityChanged(I)V
 if-eqz p1,:end
 iget-object v0,p0,Lcom/ibopro/ultra/LoginEye;->input:Landroid/widget/EditText;
 if-eqz v0,:end
 const/4 v0,0
 invoke-direct {p0,v0},Lcom/ibopro/ultra/LoginEye;->reveal(Z)V
 :end
 return-void
.end method

.method public static attach(Landroid/widget/LinearLayout;Landroid/widget/EditText;)V
 .locals 8
 invoke-virtual {p0},Landroid/view/View;->getContext()Landroid/content/Context;
 move-result-object v0
 invoke-virtual {p0},Landroid/view/View;->getResources()Landroid/content/res/Resources;
 move-result-object v1
 invoke-virtual {v1},Landroid/content/res/Resources;->getDisplayMetrics()Landroid/util/DisplayMetrics;
 move-result-object v1
 iget v1,v1,Landroid/util/DisplayMetrics;->density:F
 const v2,0x42400000
 mul-float/2addr v1,v2
 float-to-int v1,v1
 div-int/lit8 v2,v1,4
 const/4 v3,0
 new-instance v4,Landroid/widget/LinearLayout;
 invoke-direct {v4,v0},Landroid/widget/LinearLayout;-><init>(Landroid/content/Context;)V
 invoke-virtual {v4,v3,v2,v3,v2},Landroid/view/View;->setPadding(IIII)V
 const/high16 v5,0x3f800000
 new-instance v6,Landroid/widget/LinearLayout$LayoutParams;
 invoke-direct {v6,v3,v1,v5},Landroid/widget/LinearLayout$LayoutParams;-><init>(IIF)V
 iput v2,v6,Landroid/view/ViewGroup$MarginLayoutParams;->rightMargin:I
 invoke-virtual {v4,p1,v6},Landroid/view/ViewGroup;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V
 new-instance v7,Lcom/ibopro/ultra/LoginEye;
 invoke-direct {v7,v0,p1},Lcom/ibopro/ultra/LoginEye;-><init>(Landroid/content/Context;Landroid/widget/EditText;)V
 invoke-virtual {v7,v2,v2,v2,v2},Landroid/view/View;->setPadding(IIII)V
 invoke-virtual {v4,v7,v1,v1},Landroid/view/ViewGroup;->addView(Landroid/view/View;II)V
 invoke-virtual {p0,v4},Landroid/view/ViewGroup;->addView(Landroid/view/View;)V
 return-void
.end method

.method public static field(Landroid/widget/EditText;)V
 .locals 5
 new-instance v0,Landroid/graphics/drawable/StateListDrawable;
 invoke-direct {v0},Landroid/graphics/drawable/StateListDrawable;-><init>()V
 const v1,0x101009c
 filled-new-array {v1},[I
 move-result-object v1
 new-instance v2,Landroid/graphics/drawable/GradientDrawable;
 invoke-direct {v2},Landroid/graphics/drawable/GradientDrawable;-><init>()V
 const v3,0xfffff0cd
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setColor(I)V
 const v3,0x41700000
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V
 const/4 v3,5
 const v4,0xffffcf69
 invoke-virtual {v2,v3,v4},Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V
 invoke-virtual {v0,v1,v2},Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V
 const/4 v1,0
 new-array v1,v1,[I
 new-instance v2,Landroid/graphics/drawable/GradientDrawable;
 invoke-direct {v2},Landroid/graphics/drawable/GradientDrawable;-><init>()V
 const v3,0xfff3f3f5
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setColor(I)V
 const v3,0x41700000
 invoke-virtual {v2,v3},Landroid/graphics/drawable/GradientDrawable;->setCornerRadius(F)V
 const/4 v3,2
 const v4,0xffbfb9ae
 invoke-virtual {v2,v3,v4},Landroid/graphics/drawable/GradientDrawable;->setStroke(II)V
 invoke-virtual {v0,v1,v2},Landroid/graphics/drawable/StateListDrawable;->addState([ILandroid/graphics/drawable/Drawable;)V
 invoke-virtual {p0,v0},Landroid/view/View;->setBackground(Landroid/graphics/drawable/Drawable;)V
 const/16 v0,24
 const/16 v1,12
 invoke-virtual {p0,v0,v1,v0,v1},Landroid/view/View;->setPadding(IIII)V
 return-void
.end method
