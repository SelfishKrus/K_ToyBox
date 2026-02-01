using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class WaterController : MonoBehaviour
{   
    [SerializeField] public float heightIntensity = 1.0f;
    [SerializeField] public float detailHeightIntensity = 1.0f;
    [SerializeField] public float heightMapTiling = 1.0f;
    [SerializeField] public float detailHeightMapTiling = 1.0f;
    [SerializeField] public float waterF0 = 0.08f;
    [SerializeField] public float waterSpeedX = 0.75f;
    [SerializeField] public float waterSpeedY = 0.0f;
    [SerializeField] public Texture2D waterHeightMap;
    [SerializeField] public Texture2D waterDetailHeightMap;
    [SerializeField] public float planarReflectionDistortionIntensity = 0.1f;
    [SerializeField] public float planarReflectionOffsetX = 0.0f;
    [SerializeField] public float planarReflectionOffsetY = 0.0f;

    // Start is called before the first frame update
    void Start()
    {
        
    }

    // Update is called once per frame
    void Update()
    {
        
    }

    void OnValidate()
    {
        Shader.SetGlobalFloat("_HeightIntensity", heightIntensity);
        Shader.SetGlobalFloat("_DetailHeightIntensity", detailHeightIntensity);
        Shader.SetGlobalFloat("_HeightMapTiling", heightMapTiling);
        Shader.SetGlobalFloat("_DetailHeightMapTiling", detailHeightMapTiling);
        Shader.SetGlobalFloat("_WaterF0", waterF0);
        Shader.SetGlobalFloat("_WaterSpeedX", waterSpeedX);
        Shader.SetGlobalFloat("_WaterSpeedY", waterSpeedY);
        Shader.SetGlobalTexture("_WaterHeightMap", waterHeightMap);
        Shader.SetGlobalTexture("_WaterDetailHeightMap", waterDetailHeightMap);
        Shader.SetGlobalFloat("_PlanarReflectionDistortionIntensity", planarReflectionDistortionIntensity * 0.01f);
        Shader.SetGlobalFloat("_PlanarReflectionOffsetX", planarReflectionOffsetX * 0.01f);
        Shader.SetGlobalFloat("_PlanarReflectionOffsetY", planarReflectionOffsetY * 0.01f);
        
    }
}
