using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class SyncCamPos : MonoBehaviour
{
    [SerializeField] private Camera _cameraOuterWorld; 
    [SerializeField] private Transform _outerWorldTransform;
    [SerializeField] private Transform _innerWorldTransform;

    public bool isAtInnerWorld = true;

    // Start is called before the first frame update
    void Start()
    {   
        CopyMainCameraSettings();
        isAtInnerWorld = true;
    }

    // Update is called once per frame
    void Update()
    {   
        if (_cameraOuterWorld == null || _outerWorldTransform == null || _innerWorldTransform == null)
            return;
        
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

    private void MirrorCamTransformInInnerWorld()
    {
        transform.SetLocalPositionAndRotation(_cameraOuterWorld.transform.localPosition, _cameraOuterWorld.transform.localRotation);
    }

    public void SwapCamera()
    {
        if (isAtInnerWorld)
        {
            Vector3 localPos = transform.localPosition;
            Quaternion localRot = transform.localRotation;

            transform.SetParent(_outerWorldTransform);
            transform.SetLocalPositionAndRotation(localPos, localRot);
            isAtInnerWorld = false;
        }
        else
        {
            Vector3 localPos = transform.localPosition;
            Quaternion localRot = transform.localRotation;

            transform.SetParent(_innerWorldTransform);
            transform.SetLocalPositionAndRotation(localPos, localRot);
            isAtInnerWorld = true;
        }
    }
}
