using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class SyncCamPos : MonoBehaviour
{
    [SerializeField] private Camera _cameraOuterWorld; 
    [SerializeField] private Transform _outerWorldTransform;
    [SerializeField] private Transform _innerWorldTransform;

    [SerializeField] private Transform _cameraOuterRelativeTransform;

    // Start is called before the first frame update
    void Start()
    {   
        _cameraOuterRelativeTransform = new GameObject("CameraOuterRelativeTransform").transform;
        _cameraOuterRelativeTransform.hideFlags = HideFlags.HideInHierarchy;

        CopyMainCameraSettings();
    }

    // Update is called once per frame
    void Update()
    {   
        if (_cameraOuterWorld == null || _outerWorldTransform == null || _innerWorldTransform == null)
            return;
        
        GetMainCamTransformInOuterWorld();
        MirrorCamTransformInInnerWorld();

    }

    private void CopyMainCameraSettings()
    {
        Camera thisCam = GetComponent<Camera>();
        if (thisCam == null || _cameraOuterWorld == null)
            return;

        thisCam.fieldOfView = _cameraOuterWorld.fieldOfView;
        thisCam.nearClipPlane = _cameraOuterWorld.nearClipPlane;
        thisCam.farClipPlane = _cameraOuterWorld.farClipPlane;
        thisCam.orthographic = _cameraOuterWorld.orthographic;
        thisCam.orthographicSize = _cameraOuterWorld.orthographicSize;
    }

    private void GetMainCamTransformInOuterWorld()
    {
        Vector3 cameraOuterRelativePos = _outerWorldTransform.InverseTransformPoint(_cameraOuterWorld.transform.position);
        Quaternion cameraOuterRelativeRot = Quaternion.Inverse(_outerWorldTransform.rotation) * _cameraOuterWorld.transform.rotation;
        
        _cameraOuterRelativeTransform.position = cameraOuterRelativePos;
        _cameraOuterRelativeTransform.rotation = cameraOuterRelativeRot;
        _cameraOuterRelativeTransform.localScale = Vector3.one;
    }

    private void MirrorCamTransformInInnerWorld()
    {
        transform.position = _innerWorldTransform.TransformPoint(_cameraOuterRelativeTransform.position);
        transform.rotation = _innerWorldTransform.rotation * _cameraOuterRelativeTransform.rotation;
    }

    private void PrintDebugInfo()
    {
        // print target camera transform 
        if (_cameraOuterWorld != null)
        {
            Debug.Log("Target Camera Position: " + _cameraOuterWorld.transform.position);
            Debug.Log("Target Camera Rotation: " + _cameraOuterWorld.transform.rotation);
        }
    }
}
