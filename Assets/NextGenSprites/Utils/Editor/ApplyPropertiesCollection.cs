// NextGen Sprites (copyright) 2015 Ruben de la Torre, www.studio-delatorre.com

using UnityEngine;
using UnityEditor;
using NextGenSprites.PropertiesCollections;
using System;

namespace NextGenSprites.Helpers
{
	//This is a helper class to apply the Props from Editor elements
	public class ApplyPropertiesCollection : ScriptableObject
	{
		[MenuItem("GameObject/NextGenSprites/Apply Properties Collection to selection")]
		public static void ApplyPropertyCollection()
		{
			var inHierarchy = (Selection.activeObject != null && AssetDatabase.Contains(Selection.activeObject) == false);
			var _sRend = (inHierarchy) ? Selection.activeGameObject.GetComponent<SpriteRenderer>() : null;

			if (_sRend && CheckSelection(_sRend))
			{
				var sourcePath = EditorUtility.OpenFilePanel(
					string.Format("Load Propterties Collection to [{0}]", Selection.activeGameObject.name),
					"Assets",
					"asset");

				if (string.IsNullOrEmpty(sourcePath))
					return;

				var projectPath = FileUtil.GetProjectRelativePath(sourcePath);
				var collection = AssetDatabase.LoadAssetAtPath<PropertiesCollection>(projectPath);
				if (!collection)
				{
					Debug.LogWarning("Select a Properties Collection asset in this project.");
					return;
				}

				var targetMaterial = _sRend.sharedMaterial;
				Undo.RecordObject(targetMaterial, "Apply Properties Collection");
				collection.ApplyTo(targetMaterial);
				EditorUtility.SetDirty(targetMaterial);
				Debug.Log(string.Format("Property Collection {0} has been applied to the target Material {1}", collection.CollectionName, targetMaterial.name));
			}
			else
			{
				Debug.LogWarning("The selected GameObject is not a Sprite or has no Material with a NextGenSprites Shader.");
				return;
			}
		}

		//Check if the Sprite Renderer has a NGS Shader
		private static bool CheckSelection(SpriteRenderer _sRend)
		{
			var shaderName = _sRend.sharedMaterial.shader.name;
			if (shaderName.IndexOf("/", StringComparison.Ordinal) != -1)
			{
				var seek = shaderName.Substring(0, shaderName.IndexOf('/'));
				if (string.CompareOrdinal(seek, "NextGenSprites") == 0)
				{
					return true;
				}
				else
				{
					Debug.LogWarning("The Material of the selected GameObject has no NextGenSprites Shader.");
					return false;
				}
			}
			else
			{
				return false;
			}
		}
	} 
}