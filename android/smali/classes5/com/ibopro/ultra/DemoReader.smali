.class final Lcom/ibopro/ultra/DemoReader;
.super Ljava/lang/Thread;


# instance fields
.field volatile address:Ljava/lang/String;

.field final buffer:Ljava/util/concurrent/ArrayBlockingQueue;

.field private volatile connection:Ljava/net/HttpURLConnection;

.field private final request:Ljava/lang/String;

.field private final source:Ljava/lang/String;

.field private status:I


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;)V
    .registers 5

    invoke-direct {p0}, Ljava/lang/Thread;-><init>()V

    iput-object p1, p0, Lcom/ibopro/ultra/DemoReader;->source:Ljava/lang/String;

    iput-object p2, p0, Lcom/ibopro/ultra/DemoReader;->request:Ljava/lang/String;

    const/4 v1, 0x4

    new-instance v0, Ljava/util/concurrent/ArrayBlockingQueue;

    invoke-direct {v0, v1}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    iput-object v0, p0, Lcom/ibopro/ultra/DemoReader;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    return-void
.end method

.method private connect(Ljava/net/URL;)Ljava/io/InputStream;
    .registers 9

    const/4 v0, 0x0

    const/4 v1, 0x6

    :goto_2
    invoke-virtual {p0}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v3

    if-nez v3, :cond_7c

    invoke-virtual {p1}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v2

    const-string v3, "http"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_1c

    const-string v3, "https"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_7c

    :cond_1c
    invoke-virtual {p1}, Ljava/net/URL;->getUserInfo()Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_7c

    invoke-virtual {p1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v2

    check-cast v2, Ljava/net/HttpURLConnection;

    iput-object v2, p0, Lcom/ibopro/ultra/DemoReader;->connection:Ljava/net/HttpURLConnection;

    invoke-virtual {p0}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v3

    if-nez v3, :cond_7c

    invoke-virtual {v2, v0}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    invoke-virtual {v2, v0}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const v3, 0x1f40

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    const v3, 0x2ee0

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const-string v3, "User-Agent"

    const-string v4, "Imperium TVHD/72"

    invoke-virtual {v2, v3, v4}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getResponseCode()I

    move-result v3

    const/16 v4, 0x12c

    if-lt v3, v4, :cond_6b

    const/16 v4, 0x190

    if-ge v3, v4, :cond_6b

    const-string v3, "Location"

    invoke-virtual {v2, v3}, Ljava/net/HttpURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->disconnect()V

    if-eqz v3, :cond_7c

    add-int/lit8 v1, v1, -0x1

    if-lez v1, :cond_7c

    new-instance v4, Ljava/net/URL;

    invoke-direct {v4, p1, v3}, Ljava/net/URL;-><init>(Ljava/net/URL;Ljava/lang/String;)V

    move-object p1, v4

    goto :goto_2

    :cond_6b
    const/16 v4, 0x190

    if-lt v3, v4, :cond_71

    iput v3, p0, Lcom/ibopro/ultra/DemoReader;->status:I

    :cond_71
    invoke-virtual {v2}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v3

    invoke-virtual {p1}, Ljava/net/URL;->toExternalForm()Ljava/lang/String;

    move-result-object v4

    iput-object v4, p0, Lcom/ibopro/ultra/DemoReader;->address:Ljava/lang/String;

    return-object v3

    :cond_7c
    new-instance v2, Ljava/io/IOException;

    const-string v3, "Invalid catalog redirect"

    invoke-direct {v2, v3}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v2
.end method

.method private errorResult()Ljava/lang/String;
    .registers 4

    const-string v0, "!"

    iget v1, p0, Lcom/ibopro/ultra/DemoReader;->status:I

    if-lez v1, :cond_e

    invoke-static {v1}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/String;->concat(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    :cond_e
    return-object v0
.end method


# virtual methods
.method cancel()V
    .registers 3

    invoke-virtual {p0}, Ljava/lang/Thread;->interrupt()V

    iget-object v0, p0, Lcom/ibopro/ultra/DemoReader;->connection:Ljava/net/HttpURLConnection;

    if-eqz v0, :cond_f

    new-instance v1, Lcom/ibopro/ultra/DemoClose;

    invoke-direct {v1, v0}, Lcom/ibopro/ultra/DemoClose;-><init>(Ljava/net/HttpURLConnection;)V

    invoke-virtual {v1}, Ljava/lang/Thread;->start()V

    :cond_f
    return-void
.end method

.method public run()V
    .registers 10

    const/4 v0, 0x0

    iget-object v6, p0, Lcom/ibopro/ultra/DemoReader;->buffer:Ljava/util/concurrent/ArrayBlockingQueue;

    :try_start_3
    new-instance v1, Ljava/net/URL;

    iget-object v2, p0, Lcom/ibopro/ultra/DemoReader;->source:Ljava/lang/String;

    invoke-direct {v1, v2}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    new-instance v2, Ljava/net/URL;

    iget-object v3, p0, Lcom/ibopro/ultra/DemoReader;->request:Ljava/lang/String;

    invoke-direct {v2, v3}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_60

    invoke-virtual {v1}, Ljava/net/URL;->getAuthority()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2}, Ljava/net/URL;->getAuthority()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_60

    invoke-direct {p0, v2}, Lcom/ibopro/ultra/DemoReader;->connect(Ljava/net/URL;)Ljava/io/InputStream;

    move-result-object v1

    new-instance v2, Ljava/io/InputStreamReader;

    const-string v3, "UTF-8"

    invoke-direct {v2, v1, v3}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/lang/String;)V

    new-instance v1, Ljava/io/BufferedReader;

    invoke-direct {v1, v2}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V

    move-object v0, v1

    const/16 v1, 0x4000

    new-array v1, v1, [C

    :cond_42
    :goto_42
    invoke-virtual {p0}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v2

    if-nez v2, :cond_76

    invoke-virtual {v0, v1}, Ljava/io/Reader;->read([C)I

    move-result v2

    if-ltz v2, :cond_5a

    if-eqz v2, :cond_42

    new-instance v3, Ljava/lang/String;

    const/4 v4, 0x0

    invoke-direct {v3, v1, v4, v2}, Ljava/lang/String;-><init>([CII)V

    invoke-virtual {v6, v3}, Ljava/util/concurrent/ArrayBlockingQueue;->put(Ljava/lang/Object;)V

    goto :goto_42

    :cond_5a
    const-string v3, ""

    invoke-virtual {v6, v3}, Ljava/util/concurrent/ArrayBlockingQueue;->put(Ljava/lang/Object;)V

    goto :goto_76

    :cond_60
    const-string v3, "!"

    invoke-virtual {v6, v3}, Ljava/util/concurrent/ArrayBlockingQueue;->put(Ljava/lang/Object;)V
    :try_end_65
    .catch Ljava/lang/InterruptedException; {:try_start_3 .. :try_end_65} :catch_66
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_65} :catch_68

    goto :goto_76

    :catch_66
    move-exception v1

    goto :goto_76

    :catch_68
    move-exception v1

    :try_start_69
    invoke-virtual {p0}, Ljava/lang/Thread;->isInterrupted()Z

    move-result v1

    if-nez v1, :cond_76

    invoke-direct {p0}, Lcom/ibopro/ultra/DemoReader;->errorResult()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v6, v3}, Ljava/util/concurrent/ArrayBlockingQueue;->put(Ljava/lang/Object;)V
    :try_end_76
    .catch Ljava/lang/InterruptedException; {:try_start_69 .. :try_end_76} :catch_66

    :cond_76
    :goto_76
    if-eqz v0, :cond_7d

    :try_start_78
    invoke-virtual {v0}, Ljava/io/Reader;->close()V
    :try_end_7b
    .catch Ljava/io/IOException; {:try_start_78 .. :try_end_7b} :catch_7c

    goto :goto_7d

    :catch_7c
    move-exception v1

    :cond_7d
    :goto_7d
    iget-object v1, p0, Lcom/ibopro/ultra/DemoReader;->connection:Ljava/net/HttpURLConnection;

    if-eqz v1, :cond_84

    invoke-virtual {v1}, Ljava/net/HttpURLConnection;->disconnect()V

    :cond_84
    return-void
.end method
