
img1 = imread('压缩后.jpg');
subplot(2,2,1);imshow(img1);title('压缩后图片');
Logistic_jiami_Callback(img1);
%img2 = imread('加密后图像.jpg');
Logistic_jiemi_Callback(img1);
%% 混沌Logistic加密
function Logistic_jiami_Callback(handles)           % 
% hObject    handle to Logistic_jiami (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[M,N]=size(handles); % 获取图片尺寸
p1 = {'输入加密密钥： '};
p2 = {'0.1'};
p3 = inputdlg(p1,'输入加密密钥：0-1 ',1,p2);
x=str2num(p3{1});
disp('混沌Logistic加密中...');

% x=0.1;  % 定义初值x(0)=0.1 
u=4;      % 定义参数u=4

%迭代500次，达到充分混沌状态
for i=1:500 
    x=u*x*(1-x); 
end 
fprintf('x(k+1)=%d\n',x); % 输出迭代后的x的值

% picture是水印，D是水印对应的矩阵
% Imgn是混沌矩阵，Rod是水印与混沌异或结果
% img是还原出来的水印

%产生一维混沌加密序列 
A=zeros(1,M*N);     % 产生一个1-M*N的double类型的矩阵
A(1)=x;             % 定义一维混沌初值
for i=1:M*N-1 
    A(i+1)=u*A(i)*(1-A(i)); 
end

%归一化序列 
B=uint8(255*A); % 产生一个1*M×N的uint8类型的矩阵

% 转化为二维混沌加密序列
% 将矩阵B的元素返回到一个M×N的矩阵Imgn,其中Imgn是混沌矩阵
Imgn=reshape(B,M,N);   % 按照列的顺序进行转换的，也就是第一列读完，读第二列，按列存放

C=zeros(M,N); 
for x=1:M 
    for y=1:N 
        C(x,y)=handles(x,y); 
    end
end
C; 
D=uint8(C); % D是水印图像对应的矩阵

%异或操作加密(Logistic混沌序列加密)
Rod=bitxor(D,Imgn); %异或操作加密（水印矩阵和二维混沌序列异或结果）
Rod; 
%转化成uint8后图像会变成二维，原来的picture是256*256*3的三通道后面转换成256*768了，
%显示是三个图片，用rgb分别显示了，合成一个图片要用reshape（Rod，M,N/3,3）转化回去
rod=reshape(Rod,M,N/3,3); % 把Rod中元素进行重塑成M×N/3×3的矩阵
%axes(handles);        %定义图形区域axes2
%subplot(1,3,2);imshow(rod); title('Logistic混沌加密图像');
subplot(2,2,2);imshow(rod);title('Logistic混沌加密图像');
imwrite(rod,'加密后图像.jpg');
%Logistic_jiemi_Callback(rod);
%hist_im=histogram(rod); %加密后直方图
%title('Logistic混沌加密直方图');
end
%% 混沌Logistic加解密
% --- Executes on button press in Logistic_jiemi.
function Logistic_jiemi_Callback(handles)           
% hObject    handle to Logistic_jiemi (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
[M,N]=size(handles); % 获取图片尺寸
p1={'输入解密密钥： '};
p2={'0.1'};
p3 = inputdlg(p1,'输入解密密钥：0-1 ',1,p2);
x=str2num(p3{1});
disp('混沌Logistic解密中...');

% x=0.1;  % 定义初值x(0)=0.1 
u=4;      % 定义参数u=4

%迭代500次，达到充分混沌状态
for i=1:500 
    x=u*x*(1-x); 
end 
fprintf('x(k+1)=%d\n',x); % 输出迭代后的x的值

% picture是水印，D是水印对应的矩阵
% Imgn是混沌矩阵，Rod是水印与混沌异或结果
% img是还原出来的水印

%产生一维混沌加密序列 
A=zeros(1,M*N);     % 产生一个1-M*N的double类型的矩阵
A(1)=x;             % 定义一维混沌初值
for i=1:M*N-1 
    A(i+1)=u*A(i)*(1-A(i)); 
end

%归一化序列 
B=uint8(255*A); % 产生一个1*M×N的uint8类型的矩阵

% 转化为二维混沌加密序列
% 将矩阵B的元素返回到一个M×N的矩阵Imgn,其中Imgn是混沌矩阵
Imgn=reshape(B,M,N);   % 按照列的顺序进行转换的，也就是第一列读完，读第二列，按列存放

C=zeros(M,N); 
for x=1:M 
    for y=1:N 
        C(x,y)=handles(x,y); 
    end
end
C; 
D=uint8(C); % D是水印图像对应的矩阵

%异或操作加密(Logistic混沌序列加密)
Rod=bitxor(D,Imgn); %异或操作加密（水印矩阵和二维混沌序列异或结果）

%转化成uint8后图像会变成二维，原来的picture是256*256*3的三通道后面转换成256*768了，
%显示是三个图片，用rgb分别显示了，合成一个图片要用reshape（Rod，M,N/3,3）转化回去
rod=reshape(Rod,M,N/3,3); % 把Rod中元素进行重塑成M×N/3×3的矩阵
subplot(2,2,3);imshow(rod);title('Logistic混沌加密图像');
imwrite(rod,'加密后图像2.jpg');



% 进度条设置
% h = waitbar(x,'message')：x表示进度条的比例长度，message是在进度条上显示的信息
h= waitbar(0,'程序处理中，请耐心等待。。。');
for i=1:100 % computation here %
    waitbar(i/100)
end
close(h);

%异或操作解密（Logistic混沌序列解密）
Img=bitxor(Rod,Imgn);%异或操作解密 （加密图像与二维混沌序列异或进行解密）
%转化成uint8后图像会变成二维，原来的picture是256*256*3的三通道后面转换成256*768了，
%显示是三个图片，用rgb分别显示了，合成一个图片要用reshape（Img，M,N/3,3）转化回去
img=reshape(Img,M,N/3,3); 
imwrite(img,'解密后图像2.jpg');
%axes(handles.axes3);        %定义图形区域axes3
subplot(2,2,4);imshow(img); 
title('Logistic混沌解密图像');
end

%% %%%%%%%%%%%%%%%%%%%%%%%%数据传输%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function CypherflowReceive=transmission(CypherflowSend,NoisePower)

row=size(CypherflowSend,1);
col=size(CypherflowSend,2);
CypherflowSig=cell(row,col);
CypherflowSigNoise=cell(row,col);
CypherflowSigRec=cell(row,col);


%%%电平转换完成2ASK的编码
for i=1:row
    for j=1:col      
          temp01=CypherflowSend{i,j};
          tempSig=zeros(1,8);
       for k=1:8
           if(temp01(k)==1)
               tempSig(k)=1;
           else
               tempSig(k)=-1;
           end
       end
        CypherflowSig{i,j}=tempSig;
        
    end
end

% CypherflowReceive=CypherflowSig;



%%%经过信道加入加性噪声
for i=1:row
    for j=1:col      
       CypherflowSigNoise{i,j}=CypherflowSig{i,j}+10^(NoisePower/10)*randn(1,8);        
    end
end

%%%电平判决将2ASK转换为01比特
for i=1:row
    for j=1:col        
          temp01=CypherflowSigNoise{i,j};
          tempSigReceive=zeros(1,8);
       for k=1:8
           if(temp01(k)>0)
               tempSigReceive(k)=1;
           else
              tempSigReceive(k)=0;
           end
       end
       
       CypherflowSigRec{i,j}=tempSigReceive;
        
         
    end
end

%%%%得到判决后的输出信号
CypherflowReceive= CypherflowSigRec;



end
%%%%%%%%%%%%%%%%%%%%%%%%数据并串转换%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Cypher=SPconversion(Cypherflow)
row=size(Cypherflow,1);
col=size(Cypherflow,2);
temp=zeros(row,col);

for i=1:row
    for j=1:col
        
        AA=bintodec(Cypherflow{i,j});
        temp(i,j)=AA;
    end
end
Cypher=temp;
end