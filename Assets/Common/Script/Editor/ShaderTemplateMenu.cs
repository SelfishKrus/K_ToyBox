using UnityEditor;
using UnityEngine;
using System.IO;

public static class ShaderTemplateMenu
{
    private const string TemplatePath = "Assets/Common/Script/Runtime/Shader/Shader_Template_Unlit.shader";

    [MenuItem("Assets/Create/Shader/KrusShader Unlit Template", priority = 80)]
    public static void CreateUnlitShaderFromTemplate()
    {
        string templateContent = File.ReadAllText(TemplatePath);

        // Get the selected folder path or default to Assets
        string folderPath = "Assets";
        if (Selection.activeObject != null)
        {
            folderPath = AssetDatabase.GetAssetPath(Selection.activeObject);
            if (!AssetDatabase.IsValidFolder(folderPath))
            {
                folderPath = Path.GetDirectoryName(folderPath);
            }
        }

        // Create unique filename
        string newShaderPath = AssetDatabase.GenerateUniqueAssetPath(
            Path.Combine(folderPath, "NewUnlitShader.shader"));

        // Replace the shader name in the template
        string newShaderName = Path.GetFileNameWithoutExtension(newShaderPath);
        string newContent = templateContent.Replace(
            "KrusShader/Template/Unlit", 
            $"KrusShader/{newShaderName}");

        File.WriteAllText(newShaderPath, newContent);
        AssetDatabase.Refresh();

        // Select and highlight the new shader for renaming
        var newShader = AssetDatabase.LoadAssetAtPath<Shader>(newShaderPath);
        Selection.activeObject = newShader;
        EditorGUIUtility.PingObject(newShader);
    }
}