function [cumulants] = feat9_func_get_cumulants(signalData)

shape = size(signalData);
H = shape(1);
L = shape(2);
cumulants = zeros(H, 9);

for row = 1:H
    % Second-order moments
    M20 = sum(signalData(row,:).^2)/L;
    M21 = sum(abs(signalData(row,:)).^2)/L;

    % Fourth-order moments
    M40 = sum(signalData(row,:).^4)/L;
    M41 = sum(abs(signalData(row,:)).^2.*signalData(row,:).^2)/L;
    M42 = sum(abs(signalData(row,:)).^4)/L;

    % Sixth-order moments
    M60 = sum(signalData(row,:).^6)/L;
    M61 = sum(signalData(row,:).^5 .* conj(signalData(row,:)))/L;
    M62 = sum(signalData(row,:).^4 .* abs(signalData(row,:)).^2)/L;
    M63 = sum(abs(signalData(row,:)).^6)/L;

    % Second-order cumulants
    C20 = M20;
    C21 = M21;

    % Fourth-order cumulants
    C40 = M40 - 3*M20^2;
    C41 = M41 - 3*M20*M21;
    C42 = M42 - abs(M20)^2 - 2*M21^2;

    % Sixth-order cumulants
    % C60: cum[xxxxxx] = M60 - 15*M40*M20 + 30*M20^3
    C60 = M60 - 15*M40*M20 + 30*M20^3;
    % C61: cum[xxxxxx*] = M61 - 5*M41*M20 - 10*M40*M21 + 30*M20^2*M21
    C61 = M61 - 5*M41*M20 - 10*M40*M21 + 30*M20^2*M21;
    % C62: cum[xxxxx*x*] = M62 - 6*M42*M20 - 8*M41*M21 - M40*conj(M20) + 6*M40*conj(M20) + 12*M21^2*M20
    C62 = M62 - 6*M42*M20 - 8*M41*M21 - M40*conj(M20) + 6*M40*conj(M20) + 12*M21^2*M20;
    % C63: cum[xxx*x*x*] = M63 - 9*M42*M21 + 12*M21^3
    C63 = M63 - 9*M42*M21 + 12*M21^3;

    % Normalization by C21^2
    C21_modify = C21;
    C20_norm = C20/(C21_modify^2);
    C21_norm = C21/(C21_modify^2);
    C40_norm = C40/(C21_modify^2);
    C41_norm = C41/(C21_modify^2);
    C42_norm = C42/(C21_modify^2);
    C60_norm = C60/(C21_modify^2);
    C61_norm = C61/(C21_modify^2);
    C62_norm = C62/(C21_modify^2);
    C63_norm = C63/(C21_modify^2);

    cumulants(row, 1) = abs(C20_norm);
    cumulants(row, 2) = abs(C21_norm);
    cumulants(row, 3) = abs(C40_norm);
    cumulants(row, 4) = abs(C41_norm);
    cumulants(row, 5) = abs(C42_norm);
    cumulants(row, 6) = abs(C60_norm);
    cumulants(row, 7) = abs(C61_norm);
    cumulants(row, 8) = abs(C62_norm);
    cumulants(row, 9) = abs(C63_norm);

end