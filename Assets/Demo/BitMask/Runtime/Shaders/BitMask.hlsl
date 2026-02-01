#ifndef BIT_MASK_INCLUDED
#define BIT_MASK_INCLUDED

float EncodeVectorsToBitMask(half4 vec0, half4 vec1)
{
    // Convert each channel to uint (0 or 1)
    uint bit0 = (uint)vec0.r;  // vec0 Red   -> bit 0
    uint bit1 = (uint)vec0.g;  // vec0 Green -> bit 1
    uint bit2 = (uint)vec0.b;  // vec0 Blue  -> bit 2
    uint bit3 = (uint)vec0.a;  // vec0 Alpha -> bit 3
    uint bit4 = (uint)vec1.r;  // vec1 Red   -> bit 4
    uint bit5 = (uint)vec1.g;  // vec1 Green -> bit 5
    uint bit6 = (uint)vec1.b;  // vec1 Blue  -> bit 6
    uint bit7 = (uint)vec1.a;  // vec1 Alpha -> bit 7

    // Pack into 8-bit mask using bitwise OR and left shift
    uint bitmask = bit0 
                 | (bit1 << 1) 
                 | (bit2 << 2) 
                 | (bit3 << 3) 
                 | (bit4 << 4) 
                 | (bit5 << 5)
                 | (bit6 << 6)
                 | (bit7 << 7);

    // Convert to normalized [0-1] range for output
    float encoded = (float)bitmask / 255.0;
    
    return encoded;
}

void DecodeBitMaskToVectors(float encoded, out float4 vec0, out float4 vec1)
{
    // Convert from normalized [0-1] range back to 8-bit mask
    uint bitmask = (uint)(encoded * 255.0 + 0.5);

    // Extract each bit using bitwise AND and right shift
    float bit0 = (float)((bitmask >> 0) & 1);  // bit 0 -> vec0 Red
    float bit1 = (float)((bitmask >> 1) & 1);  // bit 1 -> vec0 Green
    float bit2 = (float)((bitmask >> 2) & 1);  // bit 2 -> vec0 Blue
    float bit3 = (float)((bitmask >> 3) & 1);  // bit 3 -> vec0 Alpha
    float bit4 = (float)((bitmask >> 4) & 1);  // bit 4 -> vec1 Red
    float bit5 = (float)((bitmask >> 5) & 1);  // bit 5 -> vec1 Green
    float bit6 = (float)((bitmask >> 6) & 1);  // bit 6 -> vec1 Blue
    float bit7 = (float)((bitmask >> 7) & 1);  // bit 7 -> vec1 Alpha

    // Pack bits into output vectors
    vec0 = float4(bit0, bit1, bit2, bit3);
    vec1 = float4(bit4, bit5, bit6, bit7);
}

#endif // BIT_MASK_INCLUDED