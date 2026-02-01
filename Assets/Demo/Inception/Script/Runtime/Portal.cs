using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UIElements;

public class Portal : MonoBehaviour
{   
    [SerializeField] private Transform _outerWorldTransform;
    [SerializeField] private Transform _innerWorldTransform;

    [SerializeField] private Camera _cameraInnerWorld;

    private GameObject _portalOuter;
    private GameObject _portalInner;
    private GameObject _currentPortal;

    private float _previousDot = 0f;
    private float _dot = 0f;

    public bool isAtOuterWorld = true;

    private bool _isFacingPortal;
    private bool _isAtFrontOfPortal;
    private bool _isTeleportable = false;

    // Start is called before the first frame update
    void Start()
    {
        SpawnPortalsAtInnerWorld();
        isAtOuterWorld = true;
        _portalOuter = this.gameObject;
        _currentPortal = _portalOuter;
    }

    // Update is called once per frame
    void LateUpdate()
    {
        IsAtFrontOfPortal();
        IsFacingPortal();
        IsTeleportable();
        Debug.Log($"_isAtFrontOfPortal: {_isAtFrontOfPortal}, _isFacingPortal: {_isFacingPortal}, _isTeleportable: {_isTeleportable}");

        HasCrossedPortal();
    }

    void SpawnPortalsAtInnerWorld()
    { 
        _portalInner = new GameObject($"{name}_Inner");
        _portalInner.transform.SetParent(_innerWorldTransform);
        _portalInner.transform.localPosition = transform.localPosition;
        _portalInner.transform.localRotation = transform.localRotation;
        _portalInner.transform.localScale = transform.localScale;

        var dstRenderer = _portalInner.AddComponent<MeshRenderer>();
        dstRenderer.sharedMaterials = GetComponent<MeshRenderer>().sharedMaterials;

        var dstFilter = _portalInner.AddComponent<MeshFilter>();
        dstFilter.sharedMesh = GetComponent<MeshFilter>().sharedMesh;

        var dstCollider = _portalInner.AddComponent<BoxCollider>();
        dstCollider.size = GetComponent<BoxCollider>().size;
        dstCollider.center = GetComponent<BoxCollider>().center;
        dstCollider.isTrigger = true;

        // set game object's layer as Portals
        _portalInner.layer = LayerMask.NameToLayer("Portals");
    }

    void Teleport()
    {
        // cache transform 
        Vector3 localPos = Camera.main.transform.localPosition;
        Quaternion localRot = Camera.main.transform.localRotation;

        if (isAtOuterWorld)
        {
            Camera.main.transform.SetParent(_innerWorldTransform);
        }
        else
        {
            Camera.main.transform.SetParent(_outerWorldTransform);
        }

        Camera.main.transform.SetLocalPositionAndRotation(
            localPos, 
            localRot);

        Debug.Log("Crossed Portal");

    }

    void PostTeleport()
    {
        isAtOuterWorld = !isAtOuterWorld;
        _currentPortal = isAtOuterWorld ? _portalOuter : _portalInner;
        _cameraInnerWorld.GetComponent<SyncCamPos>().SwapCamera();
    }

    void IsTeleportable()
    {
        BoxCollider portalCollider = _currentPortal.GetComponent<BoxCollider>();
        _isTeleportable = portalCollider.bounds.Contains(Camera.main.transform.position);
    }

    void HasCrossedPortal()
    {   
        Vector3 camNearClipPos = Camera.main.transform.position + Camera.main.transform.forward * Camera.main.nearClipPlane * 2;
        Vector3 portalToCam = camNearClipPos - _currentPortal.transform.position;
        float distance = portalToCam.magnitude;

        Vector3 portalNormal = _currentPortal.transform.right;
        portalToCam.Normalize();
        _dot = Vector3.Dot(portalNormal, portalToCam);
        if (System.Math.Sign(_dot) != System.Math.Sign(_previousDot))
        {   
            if (_isTeleportable)
            {
                Teleport();
                PostTeleport();
            }
        }
        _previousDot = _dot;
    }

    void IsAtFrontOfPortal()
    {
        Vector3 portalToCam = Camera.main.transform.position - _currentPortal.transform.position;
        portalToCam.Normalize();

        Vector3 portalNormal = _currentPortal.transform.right;
        _isAtFrontOfPortal = Vector3.Dot(portalNormal, portalToCam) > 0f;

        Shader.SetGlobalFloat("_IsAtFrontOfPortal", _isAtFrontOfPortal ? 1.0f : 0.0f);
    }

    void IsFacingPortal()
    {
        Vector3 portalFacingDir = _isAtFrontOfPortal ? _currentPortal.transform.right : _currentPortal.transform.right * -1f;
        _isFacingPortal = Vector3.Dot(Camera.main.transform.forward, portalFacingDir) < 0f;
        Shader.SetGlobalFloat("_IsFacingPortal", _isFacingPortal ? 1.0f : 0.0f);
    }

}
