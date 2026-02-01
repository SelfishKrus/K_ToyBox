using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class MirrorCamPos : MonoBehaviour
{   
    [SerializeField] private Transform _planeTransform;
    [SerializeField] private Transform _outerWorldTransform;
    [SerializeField] public int RtWidth = 256;

    private Camera _cachedOwnerCamera;
    private float cameraAspectRatio;

    void Awake()
    {
        _cachedOwnerCamera = GetComponent<Camera>();
    }

    // Start is called before the first frame update
    void Start()
    {
        cameraAspectRatio = Camera.main.aspect;
        RenderTexture rt = _cachedOwnerCamera.targetTexture;
        if (rt != null)
        {
            rt.width = RtWidth;
            rt.height = Mathf.RoundToInt(RtWidth / cameraAspectRatio);
        }

        Shader.SetGlobalFloat("_IsPlanarReflectionEnabled", 1.0f);
    }

    // Update is called once per frame
    void Update()
    {
        Vector3 planePoint = _planeTransform.position;
        Vector3 planeNormal = _planeTransform.up;

        // Mirror the pos 
        Vector3 mainCamLocalPos = Camera.main.transform.localPosition;
        Vector3 mainCamPos = _outerWorldTransform.TransformPoint(mainCamLocalPos);
        float distance = Vector3.Dot(mainCamPos - planePoint, planeNormal);
        Vector3 mirroredPos = mainCamPos - 2 * distance * planeNormal;
        transform.position = mirroredPos;

        // Mirror the rot 
        Vector3 forward = Vector3.Reflect(Camera.main.transform.forward, planeNormal);
        Vector3 up = Vector3.Reflect(Camera.main.transform.up, planeNormal);
        transform.rotation = Quaternion.LookRotation(forward, up);

        // Update main cam pos 
        Shader.SetGlobalVector("_MainCamPos", Camera.main.transform.position);
    }
}
