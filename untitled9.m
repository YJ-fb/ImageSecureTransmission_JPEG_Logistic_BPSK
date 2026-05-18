img1 = imread('压缩后.jpg');
figure(1);
subplot(2,2,1);imshow(img1);title('压缩后图片');
Logistic_Callback(img1);

%% 混沌Logistic加解密+MPSK调制
function Logistic_Callback(handles)   

[M,N]=size(handles); % 获取图片尺寸
p1={'输入加密密钥： '};
p2={'0.1'};
p3 = inputdlg(p1,'输入加密密钥：0-1 ',1,p2);
x = str2num(p3{1});
disp('混沌Logistic加密中...');

% x=0.1;  % 定义初值x(0)=0.1 
u=4;      % 定义参数u=4

%迭代500次，达到充分混沌状态
for i=1:500 
    x=u*x*(1-x); 
end 
fprintf('x(k+1)=%d\n',x); % 输出迭代后的x的值

%产生一维混沌加密序列 
A=zeros(1,M*N);     
A(1)=x;           
for i=1:M*N-1 
    A(i+1)=u*A(i)*(1-A(i)); 
end

%归一化序列 
B=uint8(255*A); 

% 转化为二维混沌加密序列
Imgn=reshape(B,M,N);   

C=zeros(M,N); 
for x=1:M 
    for y=1:N 
        C(x,y)=handles(x,y); 
    end
end
D=uint8(C); % D是水印图像对应的矩阵

%异或操作加密(Logistic混沌序列加密)
Rod=bitxor(D,Imgn); 
[s,z] = size(Rod); 
rod=reshape(Rod,M,N/3,3); % 把Rod中元素进行重塑成M×N/3×3的矩阵
subplot(2,2,2);imshow(rod);title('Logistic混沌加密图像');
imwrite(rod,'加密后图像.jpg');

img2 = rod;
%% BPSK调制
red= img2(:,:,1);
green = img2(:,:,2);
blue = img2(:,:,3);

red= red(:);
green = green(:);
blue = blue(:);

redbin = de2bi(red);
greenbin = de2bi(green);
bluebin = de2bi(blue);

redbin = redbin(:);
greenbin = greenbin(:);
bluebin = bluebin(:);

lena1bin =[redbin greenbin bluebin];
lena1bin = lena1bin(:);

lena1bin = double(lena1bin);

EbN0 = 6; % in dB

EbN0=10.^(EbN0/10); %信噪比，dB形式
A=1;
T=1;
Eb = 1;
N0 = Eb/EbN0;
sd = sqrt(N0*T/4);

X = normrnd(0,sd,length(lena1bin),1); %高斯白噪声
S = (lena1bin -.5)*2; %双极性不归零序列
R = S + X;
%lena1bint = R>=0;
for w = 1:length(lena1bin)
    if(R(w)>0)
        lena1bint(w) = 1;
    else
        lena1bint(w) = 0;
    end
end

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
%image(lena1_BPSK_6);%传输后图像
subplot(2,2,3);imshow(lena1_BPSK_6);title('经信道传输后图片');
Rod1 = lena1_BPSK_6;

EbN0 = 1:0.2:10;
EbN0=10.^(EbN0/10);

for i = 1:length(EbN0)
    N0 = Eb/EbN0(i);
    sd = sqrt(N0*T/4);
    it = 20; 
    X = normrnd(0,sd,length(lena1bin),it);
    S = lena1bin -.5;
    S = repmat(S,1,it);
    R = S + X;
    dem_bits = R>=0;
    erros = dem_bits ~= lena1bin;
    BER(i) = sum(sum(erros))/(length(erros)*it);%BPSK仿真误码率
end
EbN0 = 10*log10(EbN0);
Rod2 = reshape(Rod1,[s,z]);

%% Logistic混沌序列解密
h= waitbar(0,'程序处理中，请耐心等待。。。');
for i=1:100 % computation here %
    waitbar(i/100)
end
close(h);
%异或操作解密（Logistic混沌序列解密）
Img=bitxor(Rod2,Imgn);%异或操作解密
img=reshape(Img,M,N/3,3); 
imwrite(img,'解密后图像.jpg');
subplot(2,2,4);imshow(img); 
title('Logistic混沌解密图像');

figure(2);
semilogy(EbN0,BER,'M-X');
grid on;
%axis([0 10 10^-5 10^-1])
xlabel('Eb/N0(dB)');
ylabel('BER');
legend('BPSK仿真误码率');
end