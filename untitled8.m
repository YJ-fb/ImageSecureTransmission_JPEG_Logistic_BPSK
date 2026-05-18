%function transmitimage(lena1)
clear
lena1 = imread('加密后图像.jpg');

%让我们制作 3 个不同的 128x128 矩阵来表示每种颜色
red= lena1(:,:,1);
green = lena1(:,:,2);
blue = lena1(:,:,3);

%现在将它们转换成单列向量：
red= red(:);
green = green(:);
blue = blue(:);

%现在将其转换为二进制；注意我们使用的是 de2bi，这种转换意味着右边的位最有意义。
redbin = de2bi(red);
greenbin = de2bi(green);
bluebin = de2bi(blue);

%redbin、greenbin 和 bluebin 是 16384x8 矩阵。现在我们需要将其转换为单列向量
redbin = redbin(:);
greenbin = greenbin(:);
bluebin = bluebin(:);

%现在，将这三个 colmn 向量添加到另一个向量中，准备传输
lena1bin =[redbin greenbin bluebin];
lena1bin = lena1bin(:);
%让我们将其从 uint8 改为双精度，以便在添加噪声时使用
lena1bin = double(lena1bin);


%让我们传输这些比特（添加噪声），然后转换回 128x128x3 的矩阵

%我们首先需要制造自己的噪音
%假定 A = 1， T = 1
%EbN0 = 6; % in dB
%将 EbN0 转换为分贝
SUN_dB = 6;  %信噪比 dB形式
EbN0=10.^(SUN_dB/10);%Eb/N0
%A=1; %(后面没用到)
T=1;
Eb = 1 ;%原为（1/2）
N0 = Eb./EbN0; %噪声功率
sd = sqrt(N0*T/4);

%现在，制作一个与传输出来的噪声大小相同的列向量
%列向量
X = normrnd(0,sd,length(lena1bin),1); %高斯白噪声

%让我们把 1 和 0 转换成我们要发送的信号; +-AT/2
S = (lena1bin -.5)*2; %原为S = lena1bin -.5，现为双极性不归零序列

%将这些噪音添加到我们将接收到的信号中
R = S + X;

%现在，如果 R>0, 信号将更接近 0.5，因此很有可能原本是 1。
%利用同样的逻辑，当 R<0 时，原始数据很可能是 0。
%数据很可能是 0。
%现在，我们将传输的信号转换成图像、变量名末尾的 "t "代表传输的数据

%lena1bint = R>=0; %当 R>=0 时，lena1bint = 1。R<0 时 lenabint = 0。
for w = 1:length(lena1bin)
    if(R(w)>0)
        lena1bint(w) = 1;
    else
        lena1bint(w) = 0;
    end
end

%现在我们有了一个传输矢量，现在要将其转换回 128x128x3
%uint8 matrice:
lena1bint = reshape(lena1bint,131072,3);

redbint = lena1bint(:,1);
greenbint = lena1bint(:,2);
bluebint = lena1bint(:,3);

redbint = reshape(redbint,16384,8);
greenbint = reshape(greenbint,16384,8);
bluebint = reshape(bluebint,16384,8);

redt =bi2de(redbint);
greent = bi2de(greenbint);
bluet = bi2de(bluebint);

redt = reshape(redt,128,128);
greent = reshape(greent,128,128);
bluet = reshape(bluet,128,128);

lena1_BPSK_6(:,:,1) = redt;
lena1_BPSK_6(:,:,2) = greent;
lena1_BPSK_6(:,:,3) = bluet;


lena1_BPSK_6 = uint8(lena1_BPSK_6);
figure(1);
imshow(lena1_BPSK_6);

%%现在，我们有图像了

%现在让我们找出比特误码率与 EbN0 的关系

EbN0 = [1:0.2:10];
EbN0=10.^(EbN0/10);

for i = 1:length(EbN0)

    N0 = Eb/EbN0(i);

    sd = sqrt(N0*T/4);

    it = 20; 
    %it将创建无数个测量值和相同的 EbN0 值，以提高图时的准确性
    
    %产生大量噪声矩阵，长度（层） x it
    X = normrnd(0,sd,length(lena1bin),it);

    %让我们把 1 和 0 转换成我们要发送的信号; +-AT/2
    S = lena1bin -.5;
    %repmat 制作的矩阵中，每列 = 重复的 S 向量
    S = repmat(S,1,it);

    %在我们发送的信号中添加错误信息，以创建信号，我们将接收
    R = S + X;

    %当 R>0 时，原始数据很可能是 1；当 R<0 时，原始数据的百分比很可能接近 0。
    %原始数据很可能更接近 0。
    dem_bits = R>=0;

    %查找错误；查看我们发出的初始信号与我们收到的信号 
    erros = dem_bits ~= lena1bin;

    %找出传输信号中的误差比
    BER(i) = sum(sum(erros))/(length(erros)*it);
    theory_BER(i) = qfunc(sqrt(2*EbN0(i)));%理论误比特率
    %我们在一个 for 循环中创建了这个过程，因此它可以多次重复不同的 EbN0 值，
    %这样当我们将这些值绘制在图中
end


%现在，沿 Y 轴绘制带 lof 比例的数据：
EbN0 = 10*log10(EbN0);
figure(2);
semilogy(EbN0,BER);

