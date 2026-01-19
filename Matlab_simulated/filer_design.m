clc;
cof = round(Num * 2^23);
cofhex = arrayfun(@(x) upper(dec2hex(mod(x, 2^24), 6)), cof, 'UniformOutput', false);
disp(char(cofhex));
