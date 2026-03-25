clc; clear;

dc = -26;
rlc = [
    0 -3;
    1 -3;
    0 -2;
    0 -6;
    0 2;
    0 -4;
    0 1;
    0 -3;
    0 1;
    0 1;
    0 5;
    0 1;
    0 2;
    0 -1;
    0 2;
    5 -1;
    0 -1;
    0 0
];

vec = zeros(1,64);
vec(1) = dc;

idx = 2;

for k = 1:size(rlc,1)
    run = rlc(k,1);
    val = rlc(k,2);
    if run == 0 && val == 0
        break;
    end
    idx = idx + run;
    if idx <= 64
        vec(idx) = val;
        idx = idx + 1;
    end
end

zigzag_index = [
     1  2  6  7 15 16 28 29;
     3  5  8 14 17 27 30 43;
     4  9 13 18 26 31 42 44;
    10 12 19 25 32 41 45 54;
    11 20 24 33 40 46 53 55;
    21 23 34 39 47 52 56 61;
    22 35 38 48 51 57 60 62;
    36 37 49 50 58 59 63 64
];

block = zeros(8,8);
for i = 1:8
    for j = 1:8
        block(i,j) = vec(zigzag_index(i,j));
    end
end

Q = [
16 11 10 16 24 40 51 61;
12 12 14 19 26 58 60 55;
14 13 16 24 40 57 69 56;
14 17 22 29 51 87 80 62;
18 22 37 56 68 109 103 77;
24 35 55 64 81 104 113 92;
49 64 78 87 103 121 120 101;
72 92 95 98 112 100 103 99
];

F = block .* Q;

f = zeros(8,8);

for i = 0:7
    for j = 0:7
        sum_val = 0;
        for u = 0:7
            for v = 0:7
                if u == 0
                    Cu = 1/sqrt(2);
                else
                    Cu = 1;
                end
                if v == 0
                    Cv = 1/sqrt(2);
                else
                    Cv = 1;
                end
                sum_val = sum_val + Cu*Cv*F(u+1,v+1)* ...
                    cos((2*i+1)*u*pi/16)*cos((2*j+1)*v*pi/16);
            end
        end
        f(i+1,j+1) = sum_val/4;
    end
end

f = round(f);
result = f + 128;

disp('Checkpoint Matrix (Before +128)');
disp(f);
disp('Final Matrix (Scaled 0-255)');
disp(result);

original = [
52 55 61 66 70 61 64 73;
63 59 55 90 109 85 69 72;
62 59 68 113 144 104 66 73;
63 58 71 122 154 106 70 69;
67 61 68 104 126 88 68 70;
79 65 60 70 77 68 58 75;
85 71 64 59 55 61 65 83;
87 79 69 68 65 76 78 94
];

figure;
subplot(1,2,1);
imshow(uint8(result));
title('Decoded Image');

subplot(1,2,2);
imshow(uint8(original));
title('Original Image');

figure;
imagesc(result - original);
colorbar;
title('Difference Heatmap');