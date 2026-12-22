.class public Lcom/ibopro/ultra/Highlights;
.super Ljava/lang/Thread;

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public address:Ljava/lang/String;

.field public buffer:Ljava/util/concurrent/ArrayBlockingQueue;

.field public input:Ljava/io/Reader;

.field public source:Ljava/lang/String;


# direct methods
.method public constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/ArrayBlockingQueue;)V
    .registers 14

    invoke-direct {p0}, Ljava/lang/Thread;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/Highlights;->source:Ljava/lang/String;

    iput-object p2, p0, Lcom/ibopro/ultra/Highlights;->address:Ljava/lang/String;

    iput-object p3, p0, Lcom/ibopro/ultra/Highlights;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    return-void
.end method


# virtual methods
.method public chunk(Ljava/lang/String;)Ljava/lang/String;
    .registers 12

    :try_start_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v0

    if-eqz v0, :cond_64

    iget-object v0, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    if-eqz v0, :cond_d

    invoke-virtual {v0}, Ljava/io/Reader;->close()V

    :cond_d
    iget-object v1, p0, Lcom/ibopro/ultra/Highlights;->source:Ljava/lang/String;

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

    if-eqz v6, :cond_96

    invoke-virtual {v2}, Ljava/net/URL;->getAuthority()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3}, Ljava/net/URL;->getAuthority()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_96

    invoke-virtual {v3}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v0

    const v1, 0x0

    invoke-virtual {v0, v1}, Ljava/net/URLConnection;->setUseCaches(Z)V

    const v1, 0x2328

    invoke-virtual {v0, v1}, Ljava/net/URLConnection;->setConnectTimeout(I)V

    const v1, 0x32c8

    invoke-virtual {v0, v1}, Ljava/net/URLConnection;->setReadTimeout(I)V

    const-string v1, "User-Agent"

    const-string v2, "Imperium TVHD/58"

    invoke-virtual {v0, v1, v2}, Ljava/net/URLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v2

    const-string v3, "UTF-8"

    new-instance v4, Ljava/io/InputStreamReader;

    invoke-direct {v4, v2, v3}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    new-instance v0, Ljava/io/BufferedReader;

    invoke-direct {v0, v4}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V

    iput-object v0, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    :cond_64
    iget-object v0, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    if-eqz v0, :cond_92

    const v1, 0x8000

    new-array v2, v1, [C

    const v3, 0x0

    :cond_70
    const v4, 0x8000

    sub-int v4, v4, v3

    invoke-virtual {v0, v2, v3, v4}, Ljava/io/Reader;->read([CII)I

    move-result v5

    if-lez v5, :cond_7f

    add-int v3, v3, v5

    if-lt v3, v1, :cond_70

    :cond_7f
    if-eqz v3, :cond_8a

    const v1, 0x0

    new-instance v4, Ljava/lang/String;

    invoke-direct {v4, v2, v1, v3}, Ljava/lang/String;-><init>([CII)V

    return-object v4

    :cond_8a
    invoke-virtual {v0}, Ljava/io/Reader;->close()V

    const v1, 0x0

    iput-object v1, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    :cond_92
    const-string v1, ""

    return-object v1
    :try_end_95
    .catchall {:try_start_0 .. :try_end_95} :catchall_95

    :catchall_95
    move-exception v0

    :cond_96
    const v1, 0x0

    iput-object v1, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    return-object v1
.end method

.method public closeReader()V
    .registers 11

    :try_start_0
    iget-object v0, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    invoke-virtual {v0}, Ljava/io/Reader;->close()V
    :try_end_5
    .catchall {:try_start_0 .. :try_end_5} :catchall_6

    return-void

    :catchall_6
    move-exception v0

    return-void
.end method

.method public run()V
    .registers 11

    iget-object v1, p0, Lcom/ibopro/ultra/Highlights;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    iget-object v2, p0, Lcom/ibopro/ultra/Highlights;->address:Ljava/lang/String;

    :goto_4
    :try_start_4
    invoke-virtual {p0}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v3

    if-nez v3, :cond_25

    invoke-virtual {p0, v2}, Lcom/ibopro/ultra/Highlights;->chunk(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_1d

    invoke-virtual {v1, v0}, Ljava/util/concurrent/ArrayBlockingQueue;->put(Ljava/lang/Object;)V

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v3

    if-eqz v3, :cond_25

    const-string v2, ""

    goto/16 :goto_4

    :cond_1d
    const-string v0, "!"

    invoke-virtual {v1, v0}, Ljava/util/concurrent/ArrayBlockingQueue;->put(Ljava/lang/Object;)V
    :try_end_22
    .catchall {:try_start_4 .. :try_end_22} :catchall_24

    goto/16 :goto_25

    :catchall_24
    move-exception v0

    :cond_25
    :goto_25
    iget-object v0, p0, Lcom/ibopro/ultra/Highlights;->input:Ljava/io/Reader;

    if-eqz v0, :cond_2c

    invoke-virtual {p0}, Lcom/ibopro/ultra/Highlights;->closeReader()V

    :cond_2c
    return-void
.end method
